# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 3: Retrieving the Principal ID in Authentication
# Section: 3.2 The Authentication Dependency
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/core/api_auth.py only
# Purpose: add a dependency that returns authenticated principal information including principal_id
# Changes: 1 shadow source file. No DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/core/api_auth.py \
  app/core/api_auth.py.pre-principal-identity

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
source = path.read_text()

old_import = "from app.services.api_tokens import verify_token"
new_import = (
    "from app.services.api_tokens import authenticate_token, verify_token"
)
if source.count(old_import) != 1:
    raise SystemExit("AUTH_IMPORT_NOT_UNIQUE")
source = source.replace(old_import, new_import, 1)

addition = '''


def require_verifier_identity():
    """Authenticate a verifier and return token and principal identifiers."""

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
            identity = authenticate_token(token, "verify")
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
'''

if "def require_verifier_identity(" in source:
    raise SystemExit("IDENTITY_DEPENDENCY_ALREADY_EXISTS")

source = source.rstrip() + addition + "\\n"
path.write_text(source)
print("VERIFIER_IDENTITY_DEPENDENCY_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/core/api_auth.py

echo "SYNTAX_CHECK=PASS"
