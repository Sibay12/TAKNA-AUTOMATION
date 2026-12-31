"""Safe integration registry for TAKNA-AUTOMATION.

This module reports configuration only. It deliberately does not claim that an
account is connected or publish content until a real OAuth implementation and
verified platform credentials are configured.
"""
import os

PROVIDERS = {
    "youtube": {
        "label": "YouTube",
        "env": ["GOOGLE_CLIENT_ID", "GOOGLE_CLIENT_SECRET", "GOOGLE_REDIRECT_URI"],
        "scopes": ["https://www.googleapis.com/auth/youtube.upload"],
        "note": "Google OAuth consent and YouTube Data API v3 access are required."
    },
    "facebook": {
        "label": "Facebook Page",
        "env": ["META_APP_ID", "META_APP_SECRET", "META_REDIRECT_URI"],
        "scopes": ["pages_show_list", "pages_read_engagement", "pages_manage_posts"],
        "note": "Meta app review/permissions and a Facebook Page access token are required."
    },
    "instagram": {
        "label": "Instagram",
        "env": ["META_APP_ID", "META_APP_SECRET", "META_REDIRECT_URI"],
        "scopes": ["instagram_basic", "instagram_content_publish", "pages_show_list"],
        "note": "A professional Instagram account linked to a Facebook Page and approved Meta permissions are required."
    },
    "whatsapp_web": {
        "label": "WhatsApp Web (QR)",
        "env": ["WHATSAPP_TARGET_NUMBER"],
        "scopes": [],
        "note": "Pair one personal WhatsApp account by scanning the local QR code. Delivery is restricted to the configured target number."
    },
    "openrouter": {
        "label": "OmniRoute Gateway",
        "env": ["OPENROUTER_API_KEY", "OPENROUTER_BASE_URL"],
        "scopes": [],
        "note": "OmniRoute local OpenAI-compatible gateway. Connect at least one upstream provider/model inside OmniRoute first."
    },
    "ollama": {
        "label": "Ollama (local)",
        "env": ["OLLAMA_BASE_URL"],
        "scopes": [],
        "note": "Local runtime; verify the Ollama service is running."
    }
}


def integration_status():
    result = []
    for key, provider in PROVIDERS.items():
        configured = [name for name in provider["env"] if bool(os.getenv(name))]
        missing = [name for name in provider["env"] if not os.getenv(name)]
        result.append({
            "id": key,
            "label": provider["label"],
            "configured": len(missing) == 0,
            "connected": False,
            "status": "credentials_configured_oauth_pending" if not missing else "setup_required",
            "configured_fields": configured,
            "missing_fields": missing,
            "scopes": provider["scopes"],
            "note": provider["note"]
        })
    return result
