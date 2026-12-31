# WhatsApp Web QR pairing (personal account)

## Intended workflow
- Pair one personal WhatsApp account by scanning the QR code from WhatsApp > Linked devices.
- Configure one destination number in the local server environment.
- The bridge sends video files only to that configured destination.
- The browser UI never accepts an arbitrary destination number.
- Session files remain local and must never be committed to Git.

## Important limitation
This connector uses the unofficial whatsapp-web.js browser automation library. It is not the official WhatsApp Business Platform, is not endorsed by Meta, and may break when WhatsApp Web changes. Automated use may be inconsistent with WhatsApp's terms and can lead to temporary restrictions or account suspension. Use a number you control, keep volume low, and accept this risk. There is no guarantee of uninterrupted operation.

## Setup
1. Install Node.js LTS.
2. Copy .env.example to .env and set WHATSAPP_TARGET_NUMBER to one destination number in international format, digits only (country code + number, without +).
3. Start the Python API and web UI.
4. In another PowerShell window run scripts/start-whatsapp.ps1.
5. Open Admin Panel > Connections > WhatsApp Web.
6. Scan the QR from WhatsApp mobile > Linked devices > Link a device.
7. Wait until status says Connected. The paired sender account is shown by its account number.

## Video delivery
The bridge only accepts a file name inside the configured WHATSAPP_VIDEO_DIR (default data/videos). It sends only to WHATSAPP_TARGET_NUMBER. It does not expose a general send-to-any-number API. Place a completed MP4 in that directory and call the local bridge endpoint POST /send-video with JSON containing fileName and title.

## Session and security
- Local session files are stored in whatsapp-web/.session/ and ignored by Git.
- Never upload the .session directory or QR/session data to GitHub.
- Keep the bridge bound to 127.0.0.1. Do not expose port 3031 to the public internet.
- Protect the Windows account and disk. Anyone with access to the local session may control the linked WhatsApp account.
- Only send content to the single configured recipient, who should have agreed to receive it.
- Large videos may fail due to WhatsApp client/file limits or connection instability. A secure download link can be a fallback.

## Troubleshooting
- If QR is not shown, wait a few seconds and refresh the QR view.
- If the session expires, log out and scan a new QR.
- If WhatsApp Web updates break the library, update the dependency and retest.
- Do not scan a QR supplied by anyone else; only scan the QR shown by your own local TAKNA app.
