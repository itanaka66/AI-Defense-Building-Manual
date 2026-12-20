# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 2: Building the Authentication
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN AUTHENTICATION IMPLEMENTATION ====="

mkdir -p app/cli

cat > app/services/api_tokens.py <<'PY'
"""Database-backed API token management. Plaintext secrets are never stored."""

import hashlib
import hmac
import json
import re
import secrets
import sqlite3
from datetime import datetime, timedelta, timezone
from pathlib import Path

from app.services.analysis_history import DB_PATH


ALLOWED_SCOPES = frozenset({"read", "analyze"})
TOKEN_ID_PATTERN = re.compile(r"^[0-9a-f]{32}$")
DUMMY_HASH = hashlib.sha256(b"invalid-api-token-secret").hexdigest()


def _connect() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH, timeout=5.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA busy_timeout = 5000")
    conn.execute("PRAGMA synchronous = FULL")
    return conn


def initialize_api_token_store() -> None:
    with _connect() as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS api_tokens (
                token_id TEXT PRIMARY KEY,
                secret_hash TEXT NOT NULL
                    CHECK(length(secret_hash) = 64),
                name TEXT NOT NULL,
                scopes TEXT NOT NULL,
                created_at TEXT NOT NULL,
                expires_at TEXT NOT NULL,
                revoked_at TEXT,
                last_used_at TEXT
            )
        """)
        conn.execute("""
            CREATE INDEX IF NOT EXISTS idx_api_tokens_expires_at
            ON api_tokens(expires_at)
        """)


def issue_token(name: str, scopes: set[str], expires_in_days: int):
    name = name.strip()

    if not name or len(name) > 64:
        raise ValueError("Token name must contain 1 to 64 characters")
    if any(ord(ch) < 32 or ord(ch) == 127 for ch in name):
        raise ValueError("Token name contains control characters")
    if not scopes or not scopes.issubset(ALLOWED_SCOPES):
        raise ValueError("Invalid token scopes")
    if not isinstance(expires_in_days, int) or not 1 <= expires_in_days <= 365:
        raise ValueError("Expiry must be between 1 and 365 days")

    now = datetime.now(timezone.utc)
    created_at = now.isoformat()
    expires_at = (now + timedelta(days=expires_in_days)).isoformat()

    token_id = secrets.token_hex(16)
    secret = secrets.token_urlsafe(32)
    secret_hash = hashlib.sha256(secret.encode("ascii")).hexdigest()
    plaintext_token = f"{token_id}.{secret}"

    with _connect() as conn:
        conn.execute(
            """
            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                token_id,
                secret_hash,
                name,
                json.dumps(sorted(scopes), separators=(",", ":")),
                created_at,
                expires_at,
            ),
        )

    return token_id, plaintext_token


def revoke_token(token_id: str) -> bool:
    if not TOKEN_ID_PATTERN.fullmatch(token_id):
        raise ValueError("Invalid token ID")

    now = datetime.now(timezone.utc).isoformat()
    with _connect() as conn:
        cursor = conn.execute(
            """
            UPDATE api_tokens
            SET revoked_at = ?
            WHERE token_id = ? AND revoked_at IS NULL
            """,
            (now, token_id),
        )
        return cursor.rowcount == 1


def list_tokens():
    with _connect() as conn:
        rows = conn.execute("""
            SELECT token_id, name, scopes, created_at,
                   expires_at, revoked_at, last_used_at
            FROM api_tokens
            ORDER BY created_at DESC
        """).fetchall()

    return [
        {
            "token_id": row["token_id"],
            "name": row["name"],
            "scopes": json.loads(row["scopes"]),
            "created_at": row["created_at"],
            "expires_at": row["expires_at"],
            "revoked_at": row["revoked_at"],
            "last_used_at": row["last_used_at"],
        }
        for row in rows
    ]


def verify_token(plaintext_token: str, required_scope: str) -> bool:
    """Return False for invalid tokens; raise PermissionError for missing scope."""

    if required_scope not in ALLOWED_SCOPES:
        return False

    if not isinstance(plaintext_token, str) or len(plaintext_token) > 512:
        hmac.compare_digest(DUMMY_HASH, DUMMY_HASH)
        return False

    token_id, separator, secret = plaintext_token.partition(".")

    if (
        not separator
        or not TOKEN_ID_PATTERN.fullmatch(token_id)
        or not secret
        or len(secret) > 256
    ):
        supplied_hash = hashlib.sha256(b"malformed-token").hexdigest()
        hmac.compare_digest(DUMMY_HASH, supplied_hash)
        return False

    supplied_hash = hashlib.sha256(secret.encode("utf-8")).hexdigest()

    with _connect() as conn:
        row = conn.execute(
            """
            SELECT secret_hash, scopes, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

        expected_hash = row["secret_hash"] if row else DUMMY_HASH
        hash_matches = hmac.compare_digest(expected_hash, supplied_hash)

        if not row or not hash_matches:
            return False

        if row["revoked_at"] is not None:
            return False

        try:
            expiry = datetime.fromisoformat(row["expires_at"])
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            return False

        if expiry.tzinfo is None:
            return False

        if datetime.now(timezone.utc) >= expiry:
            return False

        if (
            not isinstance(scopes, list)
            or not all(scope in ALLOWED_SCOPES for scope in scopes)
        ):
            return False

        if required_scope not in scopes:
            raise PermissionError("Insufficient API token scope")

        conn.execute(
            "UPDATE api_tokens SET last_used_at = ? WHERE token_id = ?",
            (datetime.now(timezone.utc).isoformat(), token_id),
        )

    return True
PY

cat > app/core/api_auth.py <<'PY'
"""Bearer-token authentication dependencies for the API."""

import sqlite3

from fastapi import Header, HTTPException

from app.services.api_tokens import verify_token


def require_scope(required_scope: str):
    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> None:
        if not authorization:
            raise HTTPException(
                status_code=401,
                detail="Bearer token required",
                headers={"WWW-Authenticate": "Bearer"},
            )

        scheme, separator, token = authorization.partition(" ")

        if (
            not separator
            or scheme.lower() != "bearer"
            or not token
            or token.strip() != token
        ):
            raise HTTPException(
                status_code=401,
                detail="Invalid bearer authorization",
                headers={"WWW-Authenticate": "Bearer"},
            )

        try:
            valid = verify_token(token, required_scope)
        except PermissionError:
            raise HTTPException(
                status_code=403,
                detail="Insufficient API token scope",
            )
        except sqlite3.Error:
            raise HTTPException(
                status_code=503,
                detail="Authentication service temporarily unavailable",
            )

        if not valid:
            raise HTTPException(
                status_code=401,
                detail="Invalid, expired, or revoked bearer token",
                headers={"WWW-Authenticate": "Bearer"},
            )

    return dependency
PY

cat > app/cli/__init__.py <<'PY'
"""Administrative command-line tools."""
PY

cat > app/cli/api_tokens.py <<'PY'
"""Root-only API token administration CLI."""

import argparse
import os
import stat
import sys
from pathlib import Path

from app.services.api_tokens import (
    initialize_api_token_store,
    issue_token,
    list_tokens,
    revoke_token,
)


DEFAULT_TOKEN_DIR = Path(
    "/root/.local/share/ai-defense-manager/tokens"
)


def _require_root():
    if os.geteuid() != 0:
        raise PermissionError("This command must be run as root")


def _write_token_file(token: str, output: Path) -> None:
    directory = output.parent
    directory.mkdir(parents=True, exist_ok=True, mode=0o700)

    directory_stat = directory.stat()
    if directory_stat.st_uid != 0:
        raise PermissionError("Token directory must be owned by root")

    os.chmod(directory, 0o700)

    flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL
    flags |= getattr(os, "O_NOFOLLOW", 0)

    fd = os.open(output, flags, 0o600)
    try:
        os.fchmod(fd, 0o600)
        with os.fdopen(fd, "w", encoding="ascii") as stream:
            fd = -1
            stream.write(token + "\n")
            stream.flush()
            os.fsync(stream.fileno())
    finally:
        if fd >= 0:
            os.close(fd)


def main():
    parser = argparse.ArgumentParser(
        prog="aidm-api-token",
        description="Root-only AI Defense Manager API token administration",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    issue = sub.add_parser("issue")
    issue.add_argument("--name", required=True)
    issue.add_argument(
        "--scopes",
        required=True,
        help="Comma-separated scopes: read,analyze",
    )
    issue.add_argument(
        "--expires-in-days",
        type=int,
        default=90,
    )
    issue.add_argument(
        "--output",
        type=Path,
        default=DEFAULT_TOKEN_DIR / "issued-token.txt",
    )

    sub.add_parser("list")

    revoke = sub.add_parser("revoke")
    revoke.add_argument("--token-id", required=True)

    args = parser.parse_args()

    try:
        _require_root()
        initialize_api_token_store()

        if args.command == "issue":
            scopes = {
                item.strip()
                for item in args.scopes.split(",")
                if item.strip()
            }

            token_id, plaintext = issue_token(
                args.name,
                scopes,
                args.expires_in_days,
            )

            try:
                _write_token_file(plaintext, args.output)
            except Exception:
                revoke_token(token_id)
                raise

            print("TOKEN_ISSUED=YES")
            print("TOKEN_ID=", token_id)
            print("TOKEN_FILE=", args.output)
            print("TOKEN_VALUE=NOT_DISPLAYED")
            print("TOKEN_FILE_MODE=0600")

        elif args.command == "list":
            for item in list_tokens():
                print(
                    "TOKEN_ID={token_id} NAME={name!r} "
                    "SCOPES={scopes} CREATED={created_at} "
                    "EXPIRES={expires_at} REVOKED={revoked_at} "
                    "LAST_USED={last_used_at}".format(**item)
                )
            print("TOKEN_SECRET_VALUES=NOT_STORED_OR_DISPLAYED")

        elif args.command == "revoke":
            changed = revoke_token(args.token_id)
            print("TOKEN_REVOKED=", "YES" if changed else "NO_CHANGE")

    except Exception as exc:
        print("ERROR:", type(exc).__name__, file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY

echo
echo "--- 1. Patch FastAPI application and routers ---"

./venv/bin/python - <<'PY'
from pathlib import Path

main = Path("app/main.py")
analysis = Path("app/api/analysis.py")
wazuh = Path("app/api/wazuh.py")

p = main.read_text()
assert "from app.services.analysis_history import initialize_database" in p
assert "initialize_api_token_store" not in p
p = p.replace(
    "from app.services.analysis_history import initialize_database",
    "from app.services.analysis_history import initialize_database\n"
    "from app.services.api_tokens import initialize_api_token_store",
)
p = p.replace(
    "    initialize_database()\n    yield",
    "    initialize_database()\n"
    "    initialize_api_token_store()\n"
    "    yield",
)
p = p.replace(
    '    version=settings.app_version,\n    lifespan=lifespan,',
    '    version=settings.app_version,\n'
    '    docs_url=None,\n'
    '    redoc_url=None,\n'
    '    openapi_url=None,\n'
    '    lifespan=lifespan,',
)
main.write_text(p)

p = analysis.read_text()
assert "from app.core.api_auth import require_scope" not in p
p = p.replace(
    "from fastapi import APIRouter, HTTPException",
    "from fastapi import APIRouter, Depends, HTTPException\n\n"
    "from app.core.api_auth import require_scope",
)
p = p.replace(
    '@router.post(\n    "/analysis",\n    response_model=AIAnalysisProposal,\n)',
    '@router.post(\n'
    '    "/analysis",\n'
    '    response_model=AIAnalysisProposal,\n'
    '    dependencies=[Depends(require_scope("analyze"))],\n'
    ')',
)
assert 'Depends(require_scope("analyze"))' in p
analysis.write_text(p)

p = wazuh.read_text()
assert "from app.core.api_auth import require_scope" not in p
p = p.replace(
    "from fastapi import APIRouter, HTTPException, Query",
    "from fastapi import APIRouter, Depends, HTTPException, Query\n\n"
    "from app.core.api_auth import require_scope",
)
p = p.replace(
    '@router.get("/events", response_model=list[SecurityEvent])',
    '@router.get(\n'
    '    "/events",\n'
    '    response_model=list[SecurityEvent],\n'
    '    dependencies=[Depends(require_scope("read"))],\n'
    ')',
)
p = p.replace(
    '@router.post("/analyze", response_model=AIAnalysisProposal)',
    '@router.post(\n'
    '    "/analyze",\n'
    '    response_model=AIAnalysisProposal,\n'
    '    dependencies=[Depends(require_scope("analyze"))],\n'
    ')',
)
assert 'Depends(require_scope("read"))' in p
assert 'Depends(require_scope("analyze"))' in p
wazuh.write_text(p)

print("MAIN_PATCH=PASS")
print("ANALYSIS_ROUTER_PATCH=PASS")
print("WAZUH_ROUTER_PATCH=PASS")
print("DOCS_DISABLED_IN_SOURCE=YES")
PY

echo
echo "--- 2. Install root-only CLI wrapper ---"

cat > /usr/local/sbin/aidm-api-token <<'SH'
#!/bin/sh
exec /opt/ai-defense-manager/venv/bin/python \
  -m app.cli.api_tokens "$@"
SH

chown root:root /usr/local/sbin/aidm-api-token
chmod 700 /usr/local/sbin/aidm-api-token

echo
echo "--- 3. Compile all application Python files ---"
./venv/bin/python -m compileall -q app
echo "PYTHON_COMPILE=PASS"

echo
echo "--- 4. Verify systemd unit syntax (no restart) ---"
systemd-analyze verify \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "--- 5. Verify CLI help without database initialization ---"
/usr/local/sbin/aidm-api-token --help

echo
echo "--- 6. Source file hashes ---"
sha256sum \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/core/api_auth.py \
  app/services/api_tokens.py \
  app/cli/__init__.py \
  app/cli/api_tokens.py \
  /usr/local/sbin/aidm-api-token

echo
echo "SOURCE_PATCHED=YES"
echo "DATABASE_SCHEMA_CHANGED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
