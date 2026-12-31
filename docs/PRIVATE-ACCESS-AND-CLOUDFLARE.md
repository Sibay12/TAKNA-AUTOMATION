# Private access and Cloudflare Tunnel

## Access model
- Python API and built UI bind to 127.0.0.1:8000 only.
- Vite development UI binds to 127.0.0.1:5173 only.
- Every API route except /health and /auth/login requires a signed HttpOnly session cookie.
- Login credentials and signing secret are read only from the server-side .env file.
- No public registration, guest account, or second user exists.
- API documentation and OpenAPI endpoints are disabled.
- WhatsApp bridge remains bound to 127.0.0.1:3031 and its QR/status/logout endpoints are proxied through the authenticated API.

## First-time setup
1. Copy .env.example to .env in the repository root.
2. Set a unique TAKNA_LOGIN_ID and long TAKNA_LOGIN_PASSWORD.
3. Generate a signing secret with: python -c "import secrets; print(secrets.token_urlsafe(48))"
4. Put the generated value in TAKNA_AUTH_SECRET.
5. For local HTTP testing keep TAKNA_COOKIE_SECURE=false. For Cloudflare HTTPS set TAKNA_COOKIE_SECURE=true.
6. Keep .env out of GitHub; .gitignore excludes it.

## Production UI build
Run scripts/build-ui.ps1. It creates web/dist. Then run scripts/start.ps1. FastAPI serves the built UI and API on 127.0.0.1:8000. Use this as the Cloudflare Tunnel service target: http://127.0.0.1:8000.

## Cloudflare Tunnel
Route only the public hostname to http://127.0.0.1:8000. Do not route the public hostname to WhatsApp bridge port 3031 or the Vite development port 5173. Keep Cloudflare Access in front of the hostname as an additional owner-only gate if possible. The application login remains required even behind Access.

A password-protected app is not automatically invisible to the internet: its hostname can be discovered. Security depends on a strong password, HTTPS, Cloudflare Access, patched software, and not exposing extra local ports. Do not port-forward 5173, 8000, or 3031 on the router.

## Session
Sessions are signed, HttpOnly, SameSite=Strict and expire after 12 hours. Logout clears the cookie. For HTTPS through Cloudflare, secure cookies must be enabled.

## Important limitations
This is a single-owner password gate, not an audited enterprise identity system. Add Cloudflare Access policies and edge rate limiting before treating it as internet-facing. Do not share credentials or reuse a weak password.

## LAN-first rollout
Use [LOCAL-LAN-TESTING.md](LOCAL-LAN-TESTING.md) to test on the host PC and trusted home Wi-Fi before configuring Cloudflare Tunnel. The server listens on `0.0.0.0:8000` for LAN access, while the tunnel should still target `http://127.0.0.1:8000`. Do not port-forward the app ports on the router.
