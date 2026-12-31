# Architecture — Milestone 1

## Current foundation
- FastAPI service bound to localhost.
- SQLite task history in the local `data/` directory.
- JSON registry for 30 named Hindi-ready agents.
- Task requests enter a queue with ALEX as the initial coordinator.

## Planned execution model
All agents are role/persona definitions sharing one model runtime by default. ALEX decomposes a request into bounded jobs and assigns them to specialists. Results are stored as structured task artifacts; the conference UI may speak summaries, while code, JSON, and files move directly through backend channels.

## Hardware constraints
On an 8 GB RAM CPU-only Windows PC, run one small quantized model at a time and keep agent contexts short. Do not start 30 independent model processes. Use queueing and unload models between jobs. High-quality generative video is not a realistic fully-local target for this machine; the first video workflow should use still images, motion effects, Hindi narration, captions, and FFmpeg assembly.

## Approval boundaries
Require explicit user approval for external publishing, sending messages, spending money, deleting or overwriting user files, changing account settings, and exposing private data. Agent hiring/deactivation may be proposed by ALEX but cannot override system security boundaries.

## Next milestone
Add a model-provider interface with Ollama health checks, then a task worker with auditable delegation. No provider credentials are stored in source control.
