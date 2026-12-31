# Fresh Windows Setup

For a newly formatted Windows 10/11 PC:

1. Install Git for Windows if it is not installed.
2. Open PowerShell and run:

       git clone https://github.com/Sibay12/TAKNA-AUTOMATION.git
       cd TAKNA-AUTOMATION

3. Run the master setup file:

       powershell -ExecutionPolicy Bypass -File .\SETUP-TAKNA-WINDOWS.ps1

The script checks for Python 3.11 and Node.js LTS. If winget is available, it attempts to install missing prerequisites. After installing prerequisites, close PowerShell, open a new window, return to the repository folder and run the same command again.

The script creates the Python virtual environment, installs Python packages, installs frontend packages, builds the production frontend, and asks you to create a private owner Login ID and Password. It generates a random authentication secret and writes the values to the local .env file. Existing .env files are not overwritten.

4. Start the server:

       powershell -ExecutionPolicy Bypass -File .\scripts\start.ps1

5. Open http://127.0.0.1:8000 on the PC. Use the LAN URL printed by the start script on a phone connected to the same trusted Wi-Fi.

Security:
- Keep .env private; Git ignores it.
- Never paste your password or secret into ChatGPT or GitHub.
- Do not forward port 8000 on your router.
- Configure Cloudflare Tunnel only after local and LAN testing.
- Ollama, model downloads, voice engines, realistic avatars, live WebRTC and real multi-agent video streams are separate integrations; this setup script does not install them.
