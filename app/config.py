from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load_dotenv(path: Path | None = None) -> None:
    env_file = path or ROOT / ".env"
    if not env_file.exists():
        return
    for raw in env_file.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        if key.replace("_", "").isalnum() and key[0].isalpha():
            os.environ.setdefault(key, value.strip().strip("\"'"))


class Settings:
    def __init__(
        self,
        app_host: str,
        app_port: int,
        session_ttl_minutes: int,
        admin_password_hash: str,
        oracle_user: str,
        oracle_password: str,
        oracle_dsn: str,
        neo4j_uri: str,
        neo4j_user: str,
        neo4j_password: str,
        neo4j_database: str,
    ):
        self.app_host = app_host
        self.app_port = app_port
        self.session_ttl_minutes = session_ttl_minutes
        self.admin_password_hash = admin_password_hash
        self.oracle_user = oracle_user
        self.oracle_password = oracle_password
        self.oracle_dsn = oracle_dsn
        self.neo4j_uri = neo4j_uri
        self.neo4j_user = neo4j_user
        self.neo4j_password = neo4j_password
        self.neo4j_database = neo4j_database
    
    def from_env() -> "Settings":
        load_dotenv()
        return Settings(
            app_host=os.getenv("APP_HOST", "127.0.0.1"),
            app_port=int(os.getenv("APP_PORT", "8000")),
            session_ttl_minutes=int(os.getenv("SESSION_TTL_MINUTES", "480")),
            admin_password_hash=os.getenv("ADMIN_PASSWORD_HASH", ""),
            oracle_user=os.getenv("ORACLE_USER", ""),
            oracle_password=os.getenv("ORACLE_PASSWORD", ""),
            oracle_dsn=os.getenv("ORACLE_DSN", ""),
            neo4j_uri=os.getenv("NEO4J_URI", ""),
            neo4j_user=os.getenv("NEO4J_USER", ""),
            neo4j_password=os.getenv("NEO4J_PASSWORD", ""),
            neo4j_database=os.getenv("NEO4J_DATABASE", "neo4j"),
        )
