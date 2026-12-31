# 3D Avatar: editing and replacement guide

## What is currently included
The web UI contains a procedural Three.js 3D-style placeholder head/body made from simple geometry. It animates gently and changes its mouth and badge animation when the agent is marked as working or speaking. This is not a realistic human avatar, does not have a rig, and does not perform phoneme-accurate lip sync.

## Where to edit
- `web/src/avatar.js`: 3D scene, camera, lighting, head/body, eyes, mouth and animation.
- `web/src/main.js`: agent selection, displayed name/role, typing indicator and task submission.
- `web/src/style.css`: avatar frame, stage layout, colors and responsive design.

## Replace placeholder with a real 3D character
1. Create or obtain a licensed rigged GLB/GLTF character model.
2. Put the model under `web/public/avatars/` (for example `alex.glb`).
3. Load it with Three.js `GLTFLoader` in `avatar.js`.
4. Use a rig with named facial blendshapes/morph targets and viseme controls for lip sync.
5. Use an animation mixer for idle, listening, talking and working clips.
6. Keep only 1–2 detailed avatars active on an 8 GB CPU-only PC; use lightweight profile cards for other agents.

## Typing and speaking animation
- Current typing: the animated dots in `main.js` and `.typing` in `style.css`.
- Current mouth movement: `setMode('speaking')` in `avatar.js`.
- For real speech, connect TTS audio events to avatar visemes. Do not claim lip sync until audio-to-viseme timing is implemented.

## Run the UI
From the `web` folder:
```powershell
npm install
npm run dev
```
Open the local URL shown by Vite. Start the FastAPI service separately using `scripts/start.ps1`.
