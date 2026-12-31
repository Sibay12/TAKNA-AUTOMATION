# TAKNA Autonomous AI Headquarters

**Project:** TAKNA-AUTOMATION  
**Owner:** TAKNA STUDIO / TAKNA TECHNOLOGY  
**Status:** Local MVP foundation

A Windows-first, local-first multi-agent orchestration workspace. The first milestone provides a Hindi-ready agent registry, task delegation API, persistent SQLite task history, and a lightweight web API. It is a foundation—not yet a full video-generation or live-meeting product.

## Hardware-aware plan
Designed to start on Windows 11 with 8 GB RAM and CPU-only hardware. Agents share one configured model provider rather than loading 30 separate models. Video rendering is delegated to FFmpeg; high-quality generative video may require optional external compute.

## Requirements
- Windows 10/11
- Python 3.11+
- Optional: Ollama for local language-model inference
- FFmpeg (needed in a later video-rendering milestone)

## Quick start
1. Open PowerShell in this folder.
2. Run: `powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1`
3. Run: `powershell -ExecutionPolicy Bypass -File .\scripts\start.ps1`
4. Open http://127.0.0.1:8000/docs

## 3D conference UI prototype
The `web/` folder contains a lightweight Three.js procedural avatar placeholder, agent selector, typing indicator, task submission form, private login gate, and Admin Panel.
- Start the API with `scripts\\start.ps1`.
- In another PowerShell window run `scripts\\start-ui.ps1` (requires Node.js LTS).
- Edit the 3D placeholder in `web/src/avatar.js`; see `docs/3D-AVATAR-EDITING.md`.

This is a procedural 3D-style placeholder, not a realistic rigged human avatar. Real GLB/GLTF models, facial blendshapes, TTS-driven viseme lip-sync, and live multi-agent conference audio are future milestones.

## Admin Panel and integrations
The UI includes an Admin Panel tab for YouTube, Facebook Page, Instagram, WhatsApp, OpenRouter and Ollama setup readiness, plus a local publishing queue. The current integration endpoint reports configuration only; OAuth sign-in, token storage and actual social uploads are not yet implemented. See `docs/ADMIN-PANEL-AND-INTEGRATIONS.md` and `docs/INTEGRATION-ROADMAP.md`.

## API
- `GET /health` — service health
- `GET /agents` — list the 30 core agents
- `GET /tasks` — recent tasks
- `POST /tasks` — create a task for CEO-led delegation

## Safety and privacy
- Single-owner Login ID + Password gate; no public registration or guest access.
- Protected API routes use a signed HttpOnly SameSite=Strict cookie with a 12-hour expiry.
- Python API and WhatsApp bridge bind to loopback; Cloudflare should expose only the built UI/API origin on port 8000.
- Runs locally by default; no API keys are included.
- Never commit passwords, tokens, WhatsApp session files, or personal data.
- External publishing, messaging, destructive file actions, and account changes must require explicit approval.
- Optional WhatsApp personal-account QR bridge is provided as an unofficial integration; see docs/WHATSAPP-WEB-PAIRING.md. It is limited to one configured recipient and may risk account restrictions.

## Roadmap
1. Local orchestration API and agent registry.
2. Shared model adapter (Ollama / optional provider).
3. Hindi voice input/output and conference-room UI.
4. Script/storyboard and still-image video pipeline.
5. FFmpeg assembly, QA, reports, and approved delivery.
6. Optional publishing integrations with explicit permissions.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).


## Local PC and home Wi-Fi testing (before Cloudflare)
- Run `scripts\\build-ui.ps1`, then `scripts\\start.ps1`.
- Open `http://127.0.0.1:8000` on the host PC.
- On a phone connected to the same trusted Wi-Fi, open the LAN URL printed by the start script (for example `http://192.168.1.25:8000`).
- If Windows Firewall blocks access, run PowerShell as Administrator and execute `scripts\\allow-lan-firewall.ps1`. It allows port 8000 only on the Private profile.
- Do not port-forward application ports on the router. Configure Cloudflare Tunnel only after LAN testing; see [docs/LOCAL-LAN-TESTING.md](docs/LOCAL-LAN-TESTING.md).
