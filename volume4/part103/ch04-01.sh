# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 4: Making Authentication Common
# Section: 4.1 Combining the Bearer Processing
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py only
# Purpose: make Bearer authentication processing common
# Changes: 1 shadow source file. A backup is created before changes
# No changes to production source, production DB or production services

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/core/api_auth.py app/core/api_auth.py.pre-auth-refactor

cat > app/core/api_auth.py <<'PY'
"""Bearer-token authentication dependencies for the API."""

import sqlite3

from fastapi import Header, HTTPException

from app.services.api_tokens import verify_token


def _authenticate_bearer(
    authorization: str | None,
    required_scope: str,
) -> tuple[str, str]:
    """Validate a Bearer token and return its token ID and plaintext token."""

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

    token_id, token_separator, secret = token.partition(".")
    if (
        not token_separator
        or len(token_id) != 32
        or not secret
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

    return token_id, token


def require_scope(required_scope: str):
    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> None:
        _authenticate_bearer(authorization, required_scope)

    return dependency


def require_verifier():
    """Authenticate a verification token and return its token ID."""

    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> str:
        token_id, _ = _authenticate_bearer(authorization, "verify")
        return token_id

    return dependency
PY

echo "===== SYNTAX CHECK ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/core/api_auth.py

echo "AUTH_REFACTOR_SYNTAX_OK"
