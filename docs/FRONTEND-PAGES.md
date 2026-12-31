# TAKNA TECHNOLOGY Frontend Pages

This repository's web frontend provides a public multi-page corporate presentation and a private owner workspace entry point.

## Public routes

| Hash route | Page | Purpose |
|---|---|---|
| #home | Home | Corporate landing page and key highlights |
| #about | About | Company identity and approach |
| #capabilities | Capabilities | AI, software, hardware and creative technology areas |
| #ai | TAKNA AI | Platform overview and the 30-role registry |
| #products | Products | Product families |
| #skills | Skills | AI skill categories |
| #downloads | Downloads | Approved release catalogue placeholder |
| #projects | Projects | TAKNA AI, TAKNAPAY and engineering areas |
| #contact | Contact | Company identity and contact setup note |
| #login | Owner Login | Single-owner login form |
| #workspace | Private Workspace | Login gate, then existing private workspace |

## Frontend architecture

- web/src/public.js — public page templates, navigation and owner login.
- web/src/public.css — responsive public-site and login styling.
- web/src/main.js — private workspace, agent selector and authentication bootstrap.
- web/src/admin.js / admin.css — private Admin Panel prototype.
- web/src/avatar.js — procedural 3D avatar placeholder.

The public site uses hash navigation, so it can be served from the same origin and does not require server-side page routing. The backend's /auth/me and /auth/login endpoints are used for owner login.

## Local preview

For a frontend-only visual preview:
1. Open PowerShell in web.
2. Run npm install.
3. Run npm run dev.
4. Open http://127.0.0.1:5173.

For login and private workspace testing, start the FastAPI server at http://127.0.0.1:8000 as well. The Vite development server proxies API requests to port 8000.

## Production build

From the repository root run:

powershell -ExecutionPolicy Bypass -File .\\scripts\\build-ui.ps1

Then start the FastAPI server:

powershell -ExecutionPolicy Bypass -File .\\scripts\\start.ps1

The built frontend is served by FastAPI from web/dist on port 8000.

## Explicitly not represented as complete

The frontend does not itself implement:
- a live CMS or bot-managed product upload system;
- real downloadable releases before file metadata and links are configured;
- a contact-form delivery endpoint;
- OAuth flows or actual social-media publishing;
- full autonomous AI execution, speech or video-generation pipelines.

These need backend integrations and owner-approved credentials. The page copy intentionally identifies the download catalogue and contact configuration as pending rather than displaying fake working actions.
