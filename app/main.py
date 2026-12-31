from __future__ import annotations

import json
import os
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from dotenv import load_dotenv
from uuid import uuid4

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from app.integrations import integration_status
from app.publishing import create_job, init_publishing_db

ROOT = Path(__file__).resolve().parent.parent
load_dotenv(ROOT / ".env")
DATA_DIR = Path(os.environ.get("TAKNA_DATA_DIR", ROOT / "data"))
DATA_DIR.mkdir(parents=True, exist_ok=True)
DB_PATH = DATA_DIR / "takna_automation.db"
AGENTS = json.loads((ROOT / "app" / "agents.json").read_text(encoding="utf-8"))

app = FastAPI(title="TAKNA Autonomous AI Headquarters", version="0.2.0",
              description="Local-first Hindi-ready multi-agent orchestration MVP")
app.add_middleware(CORSMiddleware, allow_origins=["http://127.0.0.1:5173", "http://localhost:5173"], allow_credentials=True, allow_methods=["*"], allow_headers=["*"])


def db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    with db() as conn:
        conn.execute("""CREATE TABLE IF NOT EXISTS tasks (
            id TEXT PRIMARY KEY, prompt TEXT NOT NULL, requested_by TEXT NOT NULL,
            status TEXT NOT NULL, created_at TEXT NOT NULL
        )""")
    init_publishing_db(DB_PATH)


@app.on_event("startup")
def startup():
    init_db()


class TaskRequest(BaseModel):
    prompt: str = Field(min_length=3, max_length=4000)
    requested_by: str = Field(default="USER", max_length=80)


class PublishingRequest(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    video_path: str = Field(min_length=1, max_length=1000)
    platforms: list[str] = Field(min_length=1, max_length=3)


@app.get("/health")
def health():
    return {"status": "ok", "project": "TAKNA-AUTOMATION", "version": "0.1.0"}


@app.get("/agents")
def list_agents():
    return {"count": len(AGENTS), "agents": AGENTS}


@app.get("/tasks")
def list_tasks(limit: int = 50):
    limit = max(1, min(limit, 200))
    with db() as conn:
        rows = conn.execute(
            "SELECT id,prompt,requested_by,status,created_at FROM tasks ORDER BY created_at DESC LIMIT ?",
            (limit,),
        ).fetchall()
    return {"tasks": [dict(row) for row in rows]}


@app.post("/tasks", status_code=201)
def create_task(task: TaskRequest):
    task_id = str(uuid4())
    created_at = datetime.now(timezone.utc).isoformat()
    with db() as conn:
        conn.execute(
            "INSERT INTO tasks(id,prompt,requested_by,status,created_at) VALUES(?,?,?,?,?)",
            (task_id, task.prompt, task.requested_by, "queued", created_at),
        )
    return {"id": task_id, "status": "queued",
            "assigned_to": "ALEX", "message": "कार्य कतार में जोड़ा गया है।"}


@app.get("/integrations/status")
def integrations_status():
    return {"integrations": integration_status()}


@app.post("/publishing/queue", status_code=201)
def queue_publishing(request: PublishingRequest):
    try:
        return create_job(DB_PATH, request.title, request.video_path, request.platforms)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
