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

## API
- `GET /health` — service health
- `GET /agents` — list the 30 core agents
- `GET /tasks` — recent tasks
- `POST /tasks` — create a task for CEO-led delegation

## Safety and privacy
- Runs locally by default; no API keys are included.
- Never commit passwords, tokens, WhatsApp session files, or personal data.
- External publishing, messaging, destructive file actions, and account changes must require explicit approval.
- WhatsApp Web automation is not included in this MVP. Official integrations and platform rules must be evaluated before enabling delivery.

## Roadmap
1. Local orchestration API and agent registry.
2. Shared model adapter (Ollama / optional provider).
3. Hindi voice input/output and conference-room UI.
4. Script/storyboard and still-image video pipeline.
5. FFmpeg assembly, QA, reports, and approved delivery.
6. Optional publishing integrations with explicit permissions.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
