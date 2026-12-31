# Integration roadmap

## Implemented in this milestone
- Admin Panel tab in the local UI.
- Integration readiness endpoint for YouTube, Facebook, Instagram, WhatsApp, OpenRouter and Ollama.
- Local publishing-job queue endpoint.
- Setup documentation and secret-handling guidance.

## Not implemented yet
- Google OAuth authorization/callback/token refresh and YouTube resumable upload.
- Meta OAuth, Page selection, Instagram professional-account validation and Graph API publishing.
- WhatsApp Business API sending.
- Live conference WebRTC rooms and real-time multi-agent voice streaming.
- Encrypted OAuth token vault and account revocation controls.

These integrations need real developer app credentials, callback URLs, platform permission approval, secure token storage, and end-to-end tests. The dashboard must not claim they are connected until an authenticated account identity is verified.
