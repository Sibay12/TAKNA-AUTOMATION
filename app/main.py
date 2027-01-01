from __future__ import annotations
import hashlib, hmac, json, os, secrets, sqlite3, time, urllib.error, urllib.request
from datetime import datetime, timezone
from pathlib import Path
from uuid import uuid4
from dotenv import load_dotenv
from fastapi import Cookie, Depends, FastAPI, HTTPException, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel, Field
from app.integrations import integration_status
from app.publishing import create_job, init_publishing_db

ROOT = Path(__file__).resolve().parent.parent
load_dotenv(ROOT / ".env")
DATA_DIR = Path(os.environ.get("TAKNA_DATA_DIR") or ROOT / "data")
DATA_DIR.mkdir(parents=True, exist_ok=True)
DB_PATH = DATA_DIR / "takna_automation.db"
AGENTS = json.loads((ROOT / "app" / "agents.json").read_text(encoding="utf-8"))
LOGIN_ID = os.getenv("TAKNA_LOGIN_ID", "")
LOGIN_PASSWORD = os.getenv("TAKNA_LOGIN_PASSWORD", "")
AUTH_SECRET = os.getenv("TAKNA_AUTH_SECRET", "")
COOKIE_NAME = "takna_session"
SESSION_SECONDS = 12 * 60 * 60
COOKIE_SECURE = os.getenv("TAKNA_COOKIE_SECURE", "false").lower() in {"1", "true", "yes"}

app = FastAPI(title="TAKNA Autonomous AI Headquarters", version="0.3.0",
              description="Private local-first multi-agent workspace",
              docs_url=None, redoc_url=None, openapi_url=None)
app.add_middleware(CORSMiddleware,
    allow_origins=["http://127.0.0.1:5173", "http://localhost:5173"],
    allow_credentials=True, allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Content-Type"])

def db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def init_db():
    with db() as conn:
        conn.execute("""CREATE TABLE IF NOT EXISTS tasks (
            id TEXT PRIMARY KEY, prompt TEXT NOT NULL, requested_by TEXT NOT NULL,
            status TEXT NOT NULL, created_at TEXT NOT NULL)""")
    with db() as conn:
        conn.execute("""CREATE TABLE IF NOT EXISTS contact_enquiries (id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT NOT NULL, message TEXT NOT NULL, created_at TEXT NOT NULL)""")
    init_publishing_db(DB_PATH)

@app.on_event("startup")
def startup():
    init_db()

def session_signature(timestamp: str) -> str:
    return hmac.new(AUTH_SECRET.encode(), timestamp.encode(), hashlib.sha256).hexdigest()

def valid_session(token: str | None) -> bool:
    if not token or not AUTH_SECRET or len(AUTH_SECRET) < 32:
        return False
    try:
        timestamp, signature = token.split(".", 1)
        issued = int(timestamp)
    except (ValueError, AttributeError):
        return False
    age = int(time.time()) - issued
    return 0 <= age <= SESSION_SECONDS and secrets.compare_digest(signature, session_signature(timestamp))

def require_login(takna_session: str | None = Cookie(default=None, alias=COOKIE_NAME)):
    if not valid_session(takna_session):
        raise HTTPException(status_code=401, detail="Login required.")

class LoginRequest(BaseModel):
    login_id: str = Field(min_length=1, max_length=120)
    password: str = Field(min_length=1, max_length=300)
class TaskRequest(BaseModel):
    prompt: str = Field(min_length=3, max_length=4000)
    requested_by: str = Field(default="USER", max_length=80)
class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    agent: str = Field(default="ALEX", min_length=2, max_length=40)
class PublishingRequest(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    video_path: str = Field(min_length=1, max_length=1000)
    platforms: list[str] = Field(min_length=1, max_length=3)
class ContactRequest(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    phone: str = Field(min_length=8, max_length=20, pattern=r"^[+0-9() -]{8,20}$")
    message: str = Field(min_length=5, max_length=2000)
    consent: bool


def whatsapp_bridge_request(path: str, method: str = "GET"):
    request = urllib.request.Request("http://127.0.0.1:3031" + path, method=method)
    try:
        with urllib.request.urlopen(request, timeout=10) as result:
            return json.loads(result.read().decode("utf-8")), result.status
    except urllib.error.HTTPError as exc:
        try:
            payload = json.loads(exc.read().decode("utf-8"))
        except Exception:
            payload = {"error": "WhatsApp bridge returned an error."}
        return payload, exc.code
    except Exception as exc:
        raise HTTPException(status_code=503, detail="WhatsApp bridge unavailable. Start scripts/start-whatsapp.ps1. " + str(exc)) from exc

@app.get("/whatsapp/status")
def whatsapp_status(_=Depends(require_login)):
    payload, status = whatsapp_bridge_request("/status")
    if status >= 400:
        raise HTTPException(status_code=status, detail=payload.get("error", "Bridge error"))
    return payload

@app.get("/whatsapp/qr")
def whatsapp_qr(_=Depends(require_login)):
    payload, status = whatsapp_bridge_request("/qr")
    if status >= 400:
        raise HTTPException(status_code=status, detail=payload.get("error", "QR unavailable"))
    from fastapi.responses import JSONResponse
    return JSONResponse(payload, status_code=status)

@app.post("/whatsapp/logout")
def whatsapp_logout(_=Depends(require_login)):
    payload, status = whatsapp_bridge_request("/logout", "POST")
    if status >= 400:
        raise HTTPException(status_code=status, detail=payload.get("error", "Logout failed"))
    return payload

@app.get("/health")
def health():
    return {"status": "ok", "project": "TAKNA-AUTOMATION", "access": "private-login"}

@app.get("/updates/status")
def update_status():
    """Read-only GitHub release check; updates install on next application start."""
    url = "https://raw.githubusercontent.com/Sibay12/TAKNA-AUTOMATION/main/release-channel.json"
    try:
        request = urllib.request.Request(url, headers={"Cache-Control": "no-cache", "User-Agent": "TAKNA-AI-Updater"})
        with urllib.request.urlopen(request, timeout=8) as result:
            remote = json.loads(result.read().decode("utf-8"))
        local_path = ROOT / "release-channel.json"
        local = json.loads(local_path.read_text(encoding="utf-8")) if local_path.exists() else {}
        final = remote.get("status") == "FINAL" and remote.get("update_policy") == "final-only"
        return {"status": "ok", "channel_status": remote.get("status", "UNKNOWN"), "installed_version": local.get("version", "unknown"), "latest_version": remote.get("version", "unknown"), "update_available": bool(final and remote.get("version") and remote.get("version") != local.get("version")), "install_policy": "next-restart"}
    except Exception:
        return {"status": "unavailable", "update_available": False, "message": "GitHub update check unavailable; current TAKNA AI remains running."}

@app.post("/auth/login")
def login(request: LoginRequest, response: Response):
    if not LOGIN_ID or not LOGIN_PASSWORD or not AUTH_SECRET or len(AUTH_SECRET) < 32:
        raise HTTPException(status_code=503, detail="Configure TAKNA_LOGIN_ID, TAKNA_LOGIN_PASSWORD and 32+ character TAKNA_AUTH_SECRET in local .env.")
    id_ok = secrets.compare_digest(request.login_id.encode(), LOGIN_ID.encode())
    password_ok = secrets.compare_digest(request.password.encode(), LOGIN_PASSWORD.encode())
    if not (id_ok and password_ok):
        raise HTTPException(status_code=401, detail="Login ID या password सही नहीं है।")
    timestamp = str(int(time.time()))
    token = timestamp + "." + session_signature(timestamp)
    response.set_cookie(key=COOKIE_NAME, value=token, max_age=SESSION_SECONDS,
        httponly=True, secure=COOKIE_SECURE, samesite="strict", path="/")
    return {"status": "ok", "login_id": LOGIN_ID, "expires_in": SESSION_SECONDS}

@app.get("/auth/me")
def who_am_i(_=Depends(require_login)):
    return {"authenticated": True, "login_id": LOGIN_ID}

@app.post("/auth/logout")
def logout(response: Response, _=Depends(require_login)):
    response.delete_cookie(COOKIE_NAME, path="/", httponly=True, secure=COOKIE_SECURE, samesite="strict")
    return {"status": "logged_out"}

@app.get("/agents")
def list_agents(_=Depends(require_login)):
    return {"count": len(AGENTS), "agents": AGENTS}

@app.post("/chat")
def chat(request: ChatRequest, _=Depends(require_login)):
    api_key = os.getenv("OPENROUTER_API_KEY", "").strip()
    base_url = os.getenv("OPENROUTER_BASE_URL", "http://127.0.0.1:20128/v1").strip().rstrip("/")
    model = os.getenv("OPENROUTER_MODEL", "auto").strip()
    if not api_key:
        raise HTTPException(status_code=503, detail="OmniRoute API key missing. Set OPENROUTER_API_KEY in .env and restart TAKNA AI.")
    agent = next((item for item in AGENTS if item.get("name", "").upper() == request.agent.upper()), None)
    if not agent:
        raise HTTPException(status_code=404, detail="Unknown AI agent.")
    system_prompt = "You are " + agent["name"] + ", " + agent["role"] + ", in TAKNA AI. Reply in Hindi by default unless the owner asks for another language. Be accurate and do not claim actions you did not perform."
    payload = json.dumps({"model": model, "messages": [{"role":"system","content":system_prompt},{"role":"user","content":request.message}],"temperature":0.7}).encode("utf-8")
    outbound = urllib.request.Request(base_url + "/chat/completions", data=payload, method="POST", headers={"Authorization":"Bearer "+api_key,"Content-Type":"application/json"})
    try:
        with urllib.request.urlopen(outbound, timeout=90) as result:
            data = json.loads(result.read().decode("utf-8"))
        reply = data["choices"][0]["message"]["content"]
        if isinstance(reply, list):
            reply = " ".join(part.get("text", "") for part in reply if isinstance(part, dict))
        return {"agent":agent["name"],"model":data.get("model",model),"reply":str(reply)}
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:1200]
        raise HTTPException(status_code=502, detail="OmniRoute request failed: "+detail) from exc
    except (urllib.error.URLError, TimeoutError) as exc:
        raise HTTPException(status_code=503, detail="OmniRoute is unreachable. Start OmniRoute and verify its local port/API key.") from exc
    except (KeyError, IndexError, TypeError, ValueError) as exc:
        raise HTTPException(status_code=502, detail="Unexpected response from OmniRoute.") from exc

@app.get("/tasks")
def list_tasks(limit: int = 50, _=Depends(require_login)):
    limit = max(1, min(limit, 200))
    with db() as conn:
        rows = conn.execute("SELECT id,prompt,requested_by,status,created_at FROM tasks ORDER BY created_at DESC LIMIT ?", (limit,)).fetchall()
    return {"tasks": [dict(row) for row in rows]}

@app.post("/tasks", status_code=201)
def create_task(task: TaskRequest, _=Depends(require_login)):
    task_id = str(uuid4())
    created_at = datetime.now(timezone.utc).isoformat()
    with db() as conn:
        conn.execute("INSERT INTO tasks(id,prompt,requested_by,status,created_at) VALUES(?,?,?,?,?)",
            (task_id, task.prompt, task.requested_by, "queued", created_at))
    return {"id": task_id, "status": "queued", "assigned_to": "ALEX", "message": "कार्य कतार में जोड़ा गया है।"}

@app.post("/contact", status_code=201)
def submit_contact(request: ContactRequest):
    if not request.consent:
        raise HTTPException(status_code=400, detail="कृपया संपर्क की सहमति दें।")
    enquiry_id = str(uuid4())
    created_at = datetime.now(timezone.utc).isoformat()
    with db() as conn:
        conn.execute("INSERT INTO contact_enquiries(id,name,phone,message,created_at) VALUES(?,?,?,?,?)", (enquiry_id, request.name.strip(), request.phone.strip(), request.message.strip(), created_at))
    return {"status": "received", "id": enquiry_id}

@app.get("/contact/enquiries")
def list_contact_enquiries(_=Depends(require_login)):
    with db() as conn:
        rows = conn.execute("SELECT id,name,phone,message,created_at FROM contact_enquiries ORDER BY created_at DESC LIMIT 200").fetchall()
    return {"enquiries": [dict(row) for row in rows]}

@app.get("/integrations/status")
def integrations_status(_=Depends(require_login)):
    return {"integrations": integration_status()}

@app.post("/publishing/queue", status_code=201)
def queue_publishing(request: PublishingRequest, _=Depends(require_login)):
    try:
        return create_job(DB_PATH, request.title, request.video_path, request.platforms)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

# Serve the built UI from the same private origin when web/dist exists.
WEB_DIST = ROOT / "web" / "dist"
if WEB_DIST.is_dir():
    app.mount("/", StaticFiles(directory=WEB_DIST, html=True), name="private-ui")
