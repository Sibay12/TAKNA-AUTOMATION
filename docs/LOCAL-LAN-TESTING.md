# Local PC and home-router testing

## Test before Cloudflare

The intended rollout order is:
1. Run on the Windows PC using `http://127.0.0.1:8000`.
2. Test from phones/tablets connected to the same trusted home Wi-Fi using the PC's LAN IPv4 address, for example `http://192.168.1.25:8000`.
3. Test login, logout, workspace, admin and all required pages on each device.
4. Only after local testing, configure Cloudflare Tunnel. Tunnel service target remains `http://127.0.0.1:8000`.

## Start the LAN server

Run `scripts\\install.ps1` once, then `scripts\\build-ui.ps1` to build the production UI, then `scripts\\start.ps1`. The server binds to `0.0.0.0:8000` so it accepts requests on the PC and the home LAN. The script prints detected IPv4 addresses. Open the shown `http://PC-LAN-IP:8000` address on a phone connected to the same Wi-Fi.

If Windows Firewall blocks phone access, run PowerShell as Administrator from the project folder and execute:

```powershell
.\\scripts\\allow-lan-firewall.ps1
```

This optional rule allows inbound TCP port 8000 only on Windows' Private network profile and only for the project's Python executable. Set your trusted home Wi-Fi network to the Private profile. Do not allow this rule on Public networks. Do not configure router port forwarding for 8000, 5173 or 3031.

## Important security notes

- LAN access works only while the PC is on and the server is running.
- Phones must be on the same trusted Wi-Fi/LAN; guest Wi-Fi or client isolation may block device-to-device access.
- Use the same single owner Login ID and Password on all devices.
- Keep `.env`, login credentials and `TAKNA_AUTH_SECRET` private.
- Local HTTP is suitable for trusted home-network testing only. Do not expose port 8000 directly to the internet.
- When Cloudflare Tunnel is configured later, route the hostname to `http://127.0.0.1:8000`; enable `TAKNA_COOKIE_SECURE=true` for HTTPS and retain the application login.
- Cloudflare Tunnel is not required for local PC or home Wi-Fi testing.
