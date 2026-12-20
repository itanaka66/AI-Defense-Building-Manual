# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 1: Fixing require_identity()
# Section: 1.2 Returning 401
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: convert principal validation errors to HTTP 401
# Changes: shadow api_auth.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/core/api_auth.py")
text = path.read_text()

old = '''        except sqlite3.Error:
            raise HTTPException(
                status_code=503,
                detail="Authentication service temporarily unavailable",
            )

        if identity is None:
'''

new = '''        except sqlite3.Error:
            raise HTTPException(
                status_code=503,
                detail="Authentication service temporarily unavailable",
            )
        except ValueError:
            raise HTTPException(
                status_code=401,
                detail="Invalid bearer identity",
                headers={"WWW-Authenticate": "Bearer"},
            )

        if identity is None:
'''

if text.count(old) != 1:
    raise SystemExit("EXPECTED_EXCEPTION_BLOCK_NOT_UNIQUE")

path.write_text(text.replace(old, new, 1))
print("IDENTITY_ERROR_HANDLING_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth.TestApiAuth -v
