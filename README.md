# TAKNA Autonomous AI Headquarters

**Project:** TAKNA-AUTOMATION  
**Owner:** TAKNA STUDIO / TAKNA TECHNOLOGY  
**Status:** Local MVP foundation

A Windows-first, local-first TAKNA AI workspace with a public TAKNA TECHNOLOGY website frontend. The project includes a multi-page corporate landing experience, private owner login, a 30-role agent registry, task API and a lightweight admin prototype. Some AI, publishing and media capabilities remain staged integrations, not fully automated services.

## Hardware-aware plan
Designed to start on Windows 11 with 8 GB RAM and CPU-only hardware. Agents share one configured model provider rather than loading 30 separate models. Video rendering is delegated to FFmpeg; high-quality generative video may require optional external compute.

## Requirements
- Windows 10/11
- Python 3.11+
- Optional: Ollama for local language-model inference
- FFmpeg (needed in a later video-rendering milestone)

## One-command fresh Windows bootstrap
Open PowerShell and paste this single command. It downloads the latest `main` ZIP from GitHub, retries failed downloads, extracts the project to `%USERPROFILE%\\TAKNA-AUTOMATION`, runs the master setup, and starts the local server when setup succeeds:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force; $u='https://raw.githubusercontent.com/Sibay12/TAKNA-AUTOMATION/main/BOOTSTRAP-TAKNA.ps1'; $p=Join-Path $env:TEMP 'BOOTSTRAP-TAKNA.ps1'; Invoke-WebRequest -Uri $u -OutFile $p -UseBasicParsing; & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $p
```

The bootstrap uses bounded retries (3 attempts) for the source download and the setup script retries package installation/build steps. It does not loop forever. If Windows has just installed Python or Node.js and PATH is not refreshed, restart Windows and paste the same command again. Keep the generated `.env` file private.

## Quick start (fresh Windows)
1. Install Git for Windows if it is not already installed.
2. Clone this repository and enter its folder: `git clone https://github.com/Sibay12/TAKNA-AUTOMATION.git` then `cd TAKNA-AUTOMATION`.
3. Run the master setup: `powershell -ExecutionPolicy Bypass -File .\SETUP-TAKNA-WINDOWS.ps1`. It checks/installs prerequisites where winget is available, installs Python and frontend packages, builds the UI, and creates a local private `.env` login if one does not exist.
4. Start the server: `powershell -ExecutionPolicy Bypass -File .\scripts\start.ps1`.
5. Open http://127.0.0.1:8000. Use Owner Login to enter the private workspace.

Full clean-install guide: [docs/FRESH-WINDOWS-SETUP.md](docs/FRESH-WINDOWS-SETUP.md). Never upload `.env`.

## 3D conference UI prototype
The `web/` folder contains the public multi-page website (Home, About, Capabilities, TAKNA AI, Products, Skills, Downloads, Projects, Contact), owner login, a Three.js procedural avatar placeholder, agent selector, task submission form and Admin Panel.
- Start the API with `scripts\\start.ps1`.
- In another PowerShell window run `scripts\\start-ui.ps1` (requires Node.js LTS).
- Edit the 3D placeholder in `web/src/avatar.js`; see `docs/3D-AVATAR-EDITING.md`.

This is a procedural 3D-style placeholder, not a realistic rigged human avatar. Real GLB/GLTF models, facial blendshapes, TTS-driven viseme lip-sync, and live multi-agent conference audio are future milestones.

## Admin Panel and integrations
The private UI includes an Admin Panel for YouTube, Facebook Page, Instagram, WhatsApp, OpenRouter and Ollama setup readiness, plus a local publishing queue. The current integration endpoint reports configuration only; OAuth sign-in, token storage and actual social uploads are not yet implemented. See `docs/ADMIN-PANEL-AND-INTEGRATIONS.md` and `docs/INTEGRATION-ROADMAP.md`.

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
- Public website pages are available without logging in; private workspace APIs require the signed owner session.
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


## Public website pages
The frontend includes hash-routed public pages: Home, About, Capabilities, TAKNA AI, Products, Skills, Downloads, Projects and Contact. The owner-only login opens the private workspace. Product/download entries are intentionally not fabricated; add approved release metadata and real file links before publishing downloads.

## Frontend development preview
- From the repository root: \`cd web\`
- Run \`npm install\`
- Run \`npm run dev\`
- Open \`http://127.0.0.1:5173\` for the public website preview. API-backed login/workspace actions require the FastAPI server on port 8000.
- Production build: run \`powershell -ExecutionPolicy Bypass -File .\\scripts\\build-ui.ps1\` from the repository root.
- Then run \`scripts\\start.ps1\` and open \`http://127.0.0.1:8000\`.

The public pages are frontend-complete as a presentation layer. Contact submission, product catalogue management, real download publishing, OAuth-based social uploads and full AI execution require their respective backend integrations and approved credentials.
