/**
 * WhatsApp Cloud API Webhook Ingestion, Deduplication, Debounce & Rate-Limit Handler
 *
 * Guarantees:
 * 1. Immediate HTTP 200 OK acknowledgement (async dispatch avoids Meta webhook timeouts/retries).
 * 2. 8-day (691,200s) atomic Redis deduplication on `msg:<wamid>`.
 * 3. Delivery/read status deduplication on `(id, status)`.
 * 4. 3-second (`3000ms`) per-`wa_id` message debouncer to coalesce rapid message bursts.
 * 5. Per-`wa_id` rate limits: 15 messages/hour and 40 messages/day before invoking any LLM.
 */

import { createHmac, timingSafeEqual } from 'node:crypto';

export const MSG_DEDUPE_TTL_SECONDS = 8 * 24 * 60 * 60; // 691200s (8 days)
export const STATUS_DEDUPE_TTL_SECONDS = 2 * 24 * 60 * 60; // 172800s (48 hours)
export const DEBOUNCE_WINDOW_MS = 3_000;
export const RATE_LIMIT_HOURLY = 15;
export const RATE_LIMIT_DAILY = 40;

export interface RedisLike {
  set(key: string, value: string, mode: 'EX', ttlSeconds: number, condition: 'NX'): Promise<'OK' | null>;
  incr(key: string): Promise<number>;
  expire(key: string, ttlSeconds: number): Promise<number>;
  rpush(key: string, ...values: string[]): Promise<number>;
  lrange(key: string, start: number, stop: number): Promise<string[]>;
  del(...keys: string[]): Promise<number>;
  get(key: string): Promise<string | null>;
}

export interface WhatsAppTextMessage {
  id: string;
  from: string;
  timestamp: string;
  type: string;
  text?: { body: string };
}

export interface WhatsAppStatusEvent {
  id: string;
  status: 'sent' | 'delivered' | 'read' | 'failed';
  timestamp: string;
  recipient_id: string;
}

export interface WhatsAppWebhookPayload {
  object?: string;
  entry?: Array<{
    id: string;
    changes?: Array<{
      field: string;
      value: {
        metadata?: { phone_number_id: string; display_phone_number: string };
        messages?: WhatsAppTextMessage[];
        statuses?: WhatsAppStatusEvent[];
      };
    }>;
  }>;
}

export interface DebouncedTurn {
  phoneNumberId: string;
  waId: string;
  wamids: string[];
  combinedText: string;
  lastTimestamp: string;
}

export interface WebhookDependencies {
  redis: RedisLike;
  appSecret?: string;
  onDebouncedTurn: (turn: DebouncedTurn) => Promise<void>;
  onStatusEvent?: (status: WhatsAppStatusEvent, phoneNumberId: string) => Promise<void>;
  onRateLimitExceeded?: (waId: string, phoneNumberId: string, window: 'hourly' | 'daily') => Promise<void>;
  onError?: (err: unknown) => void;
}

const pendingDebounceTimers = new Map<string, ReturnType<typeof setTimeout>>();

/**
 * Verify Meta `X-Hub-Signature-256` against the raw request body buffer.
 */
export function verifyMetaSignature(rawBody: Buffer | string, signatureHeader: string | undefined, appSecret: string): boolean {
  if (!signatureHeader || !signatureHeader.startsWith('sha256=')) {
    return false;
  }
  const expected = createHmac('sha256', appSecret).update(rawBody).digest('hex');
  const provided = signatureHeader.slice('sha256='.length);
  const expectedBuf = Buffer.from(expected, 'utf8');
  const providedBuf = Buffer.from(provided, 'utf8');
  if (expectedBuf.length !== providedBuf.length) {
    return false;
  }
  return timingSafeEqual(expectedBuf, providedBuf);
}

/**
 * Atomic 8-day message deduplication on `msg:<wamid>`.
 * Returns true if this wamid has NOT been seen before.
 */
export async function claimWamidOnce(redis: RedisLike, wamid: string): Promise<boolean> {
  const result = await redis.set(`msg:${wamid}`, '1', 'EX', MSG_DEDUPE_TTL_SECONDS, 'NX');
  return result === 'OK';
}

/**
 * Atomic status deduplication on `(id, status)` so duplicate status callbacks are ignored.
 */
export async function claimStatusOnce(redis: RedisLike, wamid: string, status: string): Promise<boolean> {
  const result = await redis.set(`wa:status:${wamid}:${status}`, '1', 'EX', STATUS_DEDUPE_TTL_SECONDS, 'NX');
  return result === 'OK';
}

/**
 * Fixed-window per-`wa_id` rate limiter (15/hour and 40/day).
 */
export async function checkWaRateLimit(
  redis: RedisLike,
  waId: string
): Promise<{ allowed: boolean; violatedWindow?: 'hourly' | 'daily' }> {
  const hourBucket = Math.floor(Date.now() / 3_600_000);
  const dayBucket = Math.floor(Date.now() / 86_400_000);
  const hourKey = `wa:rl:hr:${waId}:${hourBucket}`;
  const dayKey = `wa:rl:day:${waId}:${dayBucket}`;

  const hourCount = await redis.incr(hourKey);
  if (hourCount === 1) {
    await redis.expire(hourKey, 3_600);
  }
  if (hourCount > RATE_LIMIT_HOURLY) {
    return { allowed: false, violatedWindow: 'hourly' };
  }

  const dayCount = await redis.incr(dayKey);
  if (dayCount === 1) {
    await redis.expire(dayKey, 86_400);
  }
  if (dayCount > RATE_LIMIT_DAILY) {
    return { allowed: false, violatedWindow: 'daily' };
  }

  return { allowed: true };
}

/**
 * Buffer inbound messages for 3 seconds per `(phoneNumberId, waId)` before dispatching a single turn.
 */
async function enqueueWithDebounce(
  deps: WebhookDependencies,
  phoneNumberId: string,
  msg: WhatsAppTextMessage
): Promise<void> {
  const waId = msg.from;
  const bufferKey = `wa:debounce:${phoneNumberId}:${waId}`;
  const body = msg.text?.body?.trim() ?? `[${msg.type}]`;

  await deps.redis.rpush(
    bufferKey,
    JSON.stringify({ id: msg.id, body, timestamp: msg.timestamp })
  );
  await deps.redis.expire(bufferKey, 60);

  const timerKey = `${phoneNumberId}:${waId}`;
  const existing = pendingDebounceTimers.get(timerKey);
  if (existing) {
    clearTimeout(existing);
  }

  const timer = setTimeout(() => {
    pendingDebounceTimers.delete(timerKey);
    void flushDebouncedMessages(deps, phoneNumberId, waId, bufferKey);
  }, DEBOUNCE_WINDOW_MS);

  pendingDebounceTimers.set(timerKey, timer);
}

async function flushDebouncedMessages(
  deps: WebhookDependencies,
  phoneNumberId: string,
  waId: string,
  bufferKey: string
): Promise<void> {
  try {
    const rawItems = await deps.redis.lrange(bufferKey, 0, -1);
    if (rawItems.length === 0) return;
    await deps.redis.del(bufferKey);

    const parsed = rawItems.map((item) => JSON.parse(item) as { id: string; body: string; timestamp: string });
    await deps.onDebouncedTurn({
      phoneNumberId,
      waId,
      wamids: parsed.map((p) => p.id),
      combinedText: parsed.map((p) => p.body).join('\n'),
      lastTimestamp: parsed[parsed.length - 1]?.timestamp ?? new Date().toISOString(),
    });
  } catch (err) {
    deps.onError?.(err);
  }
}

/**
 * Process the webhook payload asynchronously after returning HTTP 200 OK.
 */
export async function processWhatsAppWebhook(
  payload: WhatsAppWebhookPayload,
  deps: WebhookDependencies
): Promise<void> {
  if (payload.object !== 'whatsapp_business_account' || !payload.entry) {
    return;
  }

  for (const entry of payload.entry) {
    for (const change of entry.changes ?? []) {
      if (change.field !== 'messages') continue;
      const phoneNumberId = change.value.metadata?.phone_number_id ?? entry.id;

      for (const status of change.value.statuses ?? []) {
        const isNewStatus = await claimStatusOnce(deps.redis, status.id, status.status);
        if (isNewStatus && deps.onStatusEvent) {
          await deps.onStatusEvent(status, phoneNumberId);
        }
      }

      for (const msg of change.value.messages ?? []) {
        const isNewMsg = await claimWamidOnce(deps.redis, msg.id);
        if (!isNewMsg) continue;

        const rate = await checkWaRateLimit(deps.redis, msg.from);
        if (!rate.allowed) {
          if (deps.onRateLimitExceeded && rate.violatedWindow) {
            await deps.onRateLimitExceeded(msg.from, phoneNumberId, rate.violatedWindow);
          }
          continue;
        }

        await enqueueWithDebounce(deps, phoneNumberId, msg);
      }
    }
  }
}

/**
 * Framework-agnostic Fetch API POST handler (Next.js App Router / Hono / Cloudflare Workers / Node).
 * Always returns HTTP 200 OK immediately on valid payloads while scheduling async processing.
 */
export function createWhatsAppWebhookHandler(deps: WebhookDependencies) {
  return async function handlePost(request: Request): Promise<Response> {
    const rawBody = Buffer.from(await request.arrayBuffer());

    if (deps.appSecret) {
      const sig = request.headers.get('x-hub-signature-256') ?? undefined;
      if (!verifyMetaSignature(rawBody, sig, deps.appSecret)) {
        return new Response('Invalid signature', { status: 401 });
      }
    }

    let payload: WhatsAppWebhookPayload;
    try {
      payload = JSON.parse(rawBody.toString('utf8')) as WhatsAppWebhookPayload;
    } catch {
      return new Response('Invalid JSON', { status: 400 });
    }

    // Fire-and-forget async processing so Meta receives 200 OK immediately (<250ms)
    queueMicrotask(() => {
      void processWhatsAppWebhook(payload, deps).catch((err) => deps.onError?.(err));
    });

    return new Response(JSON.stringify({ status: 'accepted' }), {
      status: 200,
      headers: { 'content-type': 'application/json' },
    });
  };
}
