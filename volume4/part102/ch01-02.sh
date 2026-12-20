# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 1: The verify Scope and Authentication
# Section: 1.2 Authentication Dedicated to the Verification API
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow source only
# Purpose: add an authentication dependency function dedicated to the verification API
# Changes: shadow app/core/api_auth.py only

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/core/api_auth.py app/core/api_auth.py.pre-verifier

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
source = path.read_text()

if "def require_verifier(" in source:
    raise SystemExit("ABORT: require_verifier already exists")

addition = '''

def require_verifier():
    """Authenticate a verification token and return its token ID."""
    def dependency(
        authorization: str | None = Header(default=None, alias="Authorization"),
    ) -> str:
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
            valid = verify_token(token, "verify")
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

        return token_id

    return dependency
'''

path.write_text(source.rstrip() + addition + "\\n")
print("VERIFIER_DEPENDENCY_ADDED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile app/core/api_auth.py

echo
echo "===== AUTH MODULE ====="
sed -n '1,220p' app/core/api_auth.py
