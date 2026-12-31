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
