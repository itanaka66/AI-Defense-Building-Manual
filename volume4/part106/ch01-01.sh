# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 1: A Common Authentication Dependency
# Section: 1.1 require_identity()
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py only
# Purpose: add a common authentication dependency that returns token_id and principal_id
# Changes: 1 shadow source file. Production source, DB and services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
source = path.read_text()

start = source.find("def require_verifier_identity():")
if start < 0:
    raise SystemExit("TARGET_FUNCTION_NOT_FOUND")

replacement = '''def require_identity(required_scope: str):
    """Authenticate a token and return its token and principal identifiers."""

    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> dict[str, str]:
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
            identity = authenticate_token(token, required_scope)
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

        if identity is None:
            raise HTTPException(
                status_code=401,
                detail="Invalid, expired, revoked, or unassigned bearer token",
                headers={"WWW-Authenticate": "Bearer"},
            )

        return identity

    return dependency


def require_verifier_identity():
    """Preserve the verifier-specific dependency interface."""

    return require_identity("verify")
'''

path.write_text(source[:start] + replacement)
print("API_AUTH_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/core/api_auth.py

echo "===== NEW DEPENDENCY DEFINITIONS ====="
grep -n -A8 -E '^def require_identity|^def require_verifier_identity' app/core/api_auth.py

echo "===== SHADOW DIFF ====="
diff -u <(git show HEAD:app/core/api_auth.py 2>/dev/null || true) app/core/api_auth.py || true
