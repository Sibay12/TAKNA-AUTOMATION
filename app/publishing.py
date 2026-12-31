"""Local publishing job queue. Actual uploads require provider OAuth adapters."""
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from uuid import uuid4


def init_publishing_db(db_path: Path):
    with sqlite3.connect(db_path) as conn:
        conn.execute("""CREATE TABLE IF NOT EXISTS publishing_jobs (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            video_path TEXT NOT NULL,
            platforms TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
        )""")


def create_job(db_path: Path, title: str, video_path: str, platforms: list[str]):
    allowed = {"youtube", "facebook", "instagram"}
    if not platforms or any(p not in allowed for p in platforms):
        raise ValueError("Choose one or more supported platforms.")
    job_id = str(uuid4())
    created_at = datetime.now(timezone.utc).isoformat()
    with sqlite3.connect(db_path) as conn:
        conn.execute(
            "INSERT INTO publishing_jobs(id,title,video_path,platforms,status,created_at) VALUES(?,?,?,?,?,?)",
            (job_id, title, video_path, ",".join(platforms), "awaiting_oauth_adapter", created_at)
        )
    return {"id": job_id, "title": title, "platforms": platforms,
            "status": "awaiting_oauth_adapter", "created_at": created_at}
