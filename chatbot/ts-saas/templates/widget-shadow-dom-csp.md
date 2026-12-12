# Embeddable Chat Widget Blueprint (Shadow DOM + Cross-Origin CSP Iframe)

> Modeled on `Srproxo/ai-chat-widget-demo`, `OvidijusParsiunas/deep-chat`, and `FlowiseAI/FlowiseChatEmbed`.

## Architecture Overview
1. **Tiny Shadow DOM Launcher (`<script async src="https://cdn.example.com/widget.js" data-widget-key="pub_...">`):**
   - Renders ONLY the floating launcher button, unread badge, and mount container inside a closed/isolated **Shadow DOM** so host CSS (`* { box-sizing }`, Tailwind resets, aggressive site themes) cannot break launcher layout, and widget CSS cannot bleed onto customer sites.
2. **Cross-Origin Sandboxed Iframe (`https://widget.example.com/embed`):**
   - Loads the full `assistant-ui` / `Streamdown` conversation UI inside a separate origin `<iframe>`, giving full cookie/storage isolation from the host page.
   - `window.postMessage` bridge strictly validates `event.origin` against the tenant's registered **domain allowlist** (`widget_allowed_origins` table in Postgres) and exchanges only sanitized UI events (open/close/page-context hints — never auth secrets).
3. **Strict HTTP Security Headers on `/embed`:**
   - Dynamically set `Content-Security-Policy` per tenant widget key:
     ```http
     Content-Security-Policy:
       default-src 'self';
       script-src 'self';
       style-src 'self' 'unsafe-inline';
       connect-src 'self' https://api.example.com;
       frame-ancestors https://customer-site.com https://*.customer-site.com;
       object-src 'none';
       base-uri 'none';
     ```
   - Never serve `frame-ancestors *` for authenticated or tenant-gated customer portals; validate host origin against DB allowlist before issuing the session token.
4. **Domain-Whitelisted Server Proxy:**
   - The browser widget talks ONLY to your backend `/api/widget/chat` using a short-lived signed widget session JWT minted after verifying `Origin` / `Referer` + public `widget_key`.
   - Zero LLM provider keys, Bifrost keys, or database credentials ever touch client JavaScript.
