# API Connections

| Service | Required setup | Current status |
|---|---|---|
| YouTube | Google OAuth + YouTube Data API v3 | Configuration status only |
| Facebook Page | Meta app + Page permissions | Configuration status only |
| Instagram | Meta app + professional account + Graph API permissions | Configuration status only |
| WhatsApp | WhatsApp Business Platform | Configuration status only |
| OpenRouter | API key | Configuration status only |
| Ollama | Local service URL | Configuration status only |

No API secrets belong in source control. OAuth tokens must be encrypted at rest in a later integration milestone and never returned by status endpoints.
