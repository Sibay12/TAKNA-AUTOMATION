# Admin Panel and API Integrations

## UI
Open the local web UI and select **Admin Panel** in the top navigation. The panel provides:
- Integration readiness overview.
- YouTube / Facebook Page / Instagram / WhatsApp / AI provider setup status.
- Publishing job queue (local queue only in this milestone).
- API and OAuth setup checklist.

## Important connection semantics
The dashboard never labels a provider as connected merely because an ID or secret exists. Current backend status is configuration-only. OAuth authorization, callback handling, secure token storage, refresh, revocation, and live publishing adapters are not yet implemented. Do not enter secrets in browser forms or commit them to Git.

## YouTube
YouTube publishing uses Google OAuth, not Gmail IMAP or a Gmail password. Create a Google Cloud project, enable YouTube Data API v3, configure OAuth consent, create a Web application OAuth client, and set:
- GOOGLE_CLIENT_ID
- GOOGLE_CLIENT_SECRET
- GOOGLE_REDIRECT_URI

Use the narrowest scope required, normally youtube.upload for upload. Google verification and quota restrictions may apply.

## Facebook and Instagram
Create a Meta developer app and configure the applicable Facebook Login / Instagram Graph API products and permissions. Instagram publishing generally requires an eligible professional account linked to a Facebook Page. Set:
- META_APP_ID
- META_APP_SECRET
- META_REDIRECT_URI

Meta app review, permission approval, business/account eligibility, and API limits may apply. Do not assume a personal Facebook profile can be published to as a Page.

## WhatsApp personal account (QR pairing)
The project now includes an optional unofficial WhatsApp Web QR bridge. It pairs one personal WhatsApp account by scanning a local QR code and sends videos only to the single WHATSAPP_TARGET_NUMBER configured on the local machine. See docs/WHATSAPP-WEB-PAIRING.md. This is not the official Business API, is not endorsed by Meta, can break after WhatsApp Web updates, and may risk account restrictions. Session data stays on the user's PC and is excluded from Git.

## Local secrets
Copy .env.example to .env and fill values locally. Keep .env out of Git. For hosted deployments use the host's secret/environment-variable manager. Rotate any key that is accidentally committed.

## Publishing
The current publishing queue records jobs and selected platforms. It does not upload videos yet. Implement provider-specific OAuth adapters and upload resumable video jobs before enabling automatic publishing. Require explicit user approval before first publishing to each account and offer a review/preview step.


## OmniRoute AI gateway (TAKNA AI chat)

TAKNA AI uses OmniRoute as its OpenAI-compatible gateway. Start OmniRoute on the same Windows PC as TAKNA AI and open its local dashboard at http://localhost:20128. In OmniRoute, connect at least one upstream provider/model and create an OmniRoute API key. A gateway key by itself does not provide model access; upstream provider credentials, free-tier eligibility, quotas and provider terms still apply.

Add these values to the private local `.env` file (not to GitHub):

```dotenv
OPENROUTER_BASE_URL=http://127.0.0.1:20128/v1
OPENROUTER_API_KEY=PASTE_THE_KEY_CREATED_IN_OMNIROUTE
OPENROUTER_MODEL=auto
```

Restart TAKNA AI after saving the file. The owner-only `POST /chat` endpoint sends agent messages to `/chat/completions` on the configured gateway. The gateway must remain running while TAKNA AI is using it. If you use a different port, update `OPENROUTER_BASE_URL` to match OmniRoute's displayed local endpoint. Never share or commit the key.

## Agent text-to-speech

Agent replies are read using the browser's built-in Speech Synthesis engine, with a Hindi locale preference and individual rate/pitch profiles per agent. The actual voice names available depend on the operating system, browser and installed language voices. Different profile settings do not guarantee 30 unique human voices. For guaranteed distinct neural voices, connect a dedicated TTS provider and configure one voice ID per agent; that provider and its credentials are not included in this browser-only implementation.
