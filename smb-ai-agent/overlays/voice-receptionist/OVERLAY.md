# Overlay: AI Voice Receptionist (Managed & Self-Hosted)

Production architecture, telephony transfer safety, regulatory compliance, and cost auditing for SMB AI voice receptionists.

> **Unit-Economics Warning:** Adding voice to even **10% of SMB volume** adds **$72–$112/mo** on top of a sub-$50/mo text stack. Gate voice behind a real business case (missed-call recovery, high-ticket bookings) and enforce strict per-call duration caps (`maxDurationSeconds`).

---

## 1. Architecture Tiering: Managed vs. Self-Hosted

| Monthly Volume | Recommended Stack | Typical Cost / Min | Why |
|---|---|---|---|
| **< 10,000 min/mo** (Most single SMBs) | **Retell AI** or **Vapi** + **Plivo** or **Telnyx** SIP trunk | Retell: **$0.12–$0.19/min**; Vapi: **$0.09–$0.17/min** | Zero media-server ops, built-in PSTN jitter buffers, fast launch |
| **>= 10,000 min/mo** (High-volume / Agency scale) | **LiveKit Agents v1.9.2** or **Pipecat (Smart Turn v3)** + LiveKit SIP / Telnyx / Plivo | Infra + raw STT/LLM/TTS (**~$0.03–$0.06/min**) | Eliminates per-minute platform markup, full control over turn detection & audio pipeline |

- **SIP Trunking:** Prefer **Telnyx** or **Plivo** elastic SIP trunks over higher-markup legacy carriers unless client already has an established Twilio/PBX contract.
- **Tool Boundary:** Voice agent uses the exact same deterministic backend tools (Cal.com booking, CRM E.164 lookup, payment link SMS/WhatsApp dispatch) as text channels—never let the voice LLM invent prices, hours, or confirmation numbers.

---

## 2. Semantic Turn Detection & Telephony Noise Cancellation

Naive energy-based VAD (e.g., fixed `500ms` silence timeout) cuts off callers when they pause while reading a phone number, address, or appointment date.

- **Semantic Turn Detection (Required):**
  - **Self-Hosted:** Use **Pipecat Smart Turn v3** or **LiveKit Agents v1.9.2** multilingual turn-detector model alongside Silero VAD so end-of-turn fires on *semantic completion*, not just brief acoustic pauses.
  - **Managed (Retell / Vapi):** Enable semantic endpointing / smart-turn sensitivity and configure increased patience during structured data collection (phone, email, postal code).
- **Telephony Noise Cancellation (Required):**
  - Enable **Krisp BVC Telephony** (`noise_cancellation.BVCTelephony()` in LiveKit Agents v1.9.2, or equivalent telephony BVC in Retell/Vapi) tuned for **8 kHz PSTN G.711 mu-law/a-law** audio.
  - Never ship raw PSTN audio to STT without background-voice/noise suppression; street noise and speakerphone echo cause false barge-ins and phantom transcripts.

---

## 3. Conference Warm-Transfer Rooms (Never Blind SIP REFER)

- **Blocked:** **NEVER use blind `SIP REFER`** for human receptionist or owner handoffs. Blind `REFER` drops call context, breaks silently on many carrier/PBX call-forwarding setups, and leaves callers stranded on unanswered rings.
- **Required Pattern — Conference Warm-Transfer Room:**
  1. Place the caller in an active **conference / SIP bridge room** with hold audio or brief reassurance ("Connecting you to the front desk now—please hold for a moment").
  2. Dial the human agent/owner as a second outbound SIP participant into a **whisper/staging leg** (or muted-caller room state).
  3. Play a concise **2–4 second AI whisper summary** to the human (*"Incoming from Alex regarding rescheduling tomorrow's 2 PM consultation"*).
  4. Bridge the caller and human into the conference room and disconnect the AI bot leg.
- **Deterministic Voicemail / Callback Fallback:**
  - Set a strict dial timeout (e.g., **20–25 seconds**) or `no-answer` / `busy` status handler.
  - If the human does not answer: return the AI leg to the caller, offer to book a callback slot or record a voicemail summary, and immediately send a **Chatwoot private note + SMS/WhatsApp alert** to the owner with the caller's E.164 number and summary.

---

## 4. Regulatory Compliance (US FCC & India TRAI)

### US FCC TCPA Revocation Rules (Effective Nov 25, 2026)
Violations carry **$500 per call** statutory damages (**$1,500 per call** for willful/knowing violations):
- **Revocation by Any Reasonable Means:** Honor consent revocation spoken naturally during a call (*"stop calling me"*, *"take me off your list"*), via DTMF opt-out, via SMS (`STOP`, `QUIT`, `END`, `CANCEL`, `UNSUBSCRIBE`), or via email.
- **Nov 25, 2026 Enforcement:** Immediately flag `dnc_revoked = true` in the CRM/DB and suppress all outbound automated/AI calls and texts. While FCC rules set a maximum 10-business-day processing ceiling, enforce **real-time immediate suppression** in code and treat scope broadly across outbound campaigns unless the customer explicitly opts back in.
- **No Post-Revocation Marketing:** At most one immediate, strictly non-marketing confirmation text (if initiated via SMS) is permitted; never send follow-up promotional nudges.
- **Consent Gate:** Outbound AI/prerecorded marketing calls require documented Prior Express Written Consent (PEWC).

### India TRAI Regulations (Effective Sep 18, 2026)
- **Mandatory Upfront AI-Voice Disclosure:** Every automated/AI voice interaction MUST announce at the very start of the call that the caller is speaking with an AI assistant on behalf of `<Business Name>`.
- **Mandatory Numbering Series:**
  - **`140` series:** Promotional / telemarketing calls (subject to DND scrubbing and consent).
  - **`1600` / `1601` series:** Transactional, service, and regulated entity calls per TRAI numbering directives.
- **Never** use standard 10-digit mobile/landline CLIs for automated bulk outbound calling.

---

## 5. Vapi Dual-Channel STT & Burst Multiplier Audit

When operating on **Vapi** (or any managed voice aggregator), audit invoices and call configs weekly against these hidden cost multipliers:
1. **Dual-Channel STT (`dualChannel`):** Stereo / dual-channel transcription transcribes caller and assistant legs separately, **doubling per-minute STT charges**. Keep single-channel inbound transcription unless compliance explicitly mandates stereo separation.
2. **Concurrency / Burst Multiplier:** Exceeding included concurrent call slots triggers per-minute **burst multipliers** or concurrency-pack fees. Cap outbound dial concurrency below the plan's included ceiling.
3. **Add-On Minimums:** Audit custom voice cloning, premium TTS tiers, and ambient office noise audio fees against actual `< $0.17/min` target unit economics.
4. **Hard Call Limits:** Set `maxDurationSeconds` (e.g., `420`–`600`s) and silence-hangup timeouts (`silenceTimeoutSeconds: 20`) on every assistant configuration to prevent stuck SIP channels from burning minutes.

---

## 6. Required Environment Variables

```env
VOICE_PROVIDER=retell
RETELL_API_KEY=
VAPI_API_KEY=
LIVEKIT_URL=
LIVEKIT_API_KEY=
LIVEKIT_API_SECRET=
SIP_TRUNK_PROVIDER=telnyx
PLIVO_AUTH_ID=
PLIVO_AUTH_TOKEN=
TELNYX_API_KEY=
WARM_TRANSFER_TARGET_NUMBER=
VOICEMAIL_FALLBACK_TIMEOUT_SEC=25
```
