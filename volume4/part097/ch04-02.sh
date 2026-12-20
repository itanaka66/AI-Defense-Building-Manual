# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 97 — Chapter 4: Checking the Report over HTTP
# Section: 4.2 Token Scope Separation
# Run on: VM 230
# Script 2 of chapter 4 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  TOKEN_FILE="$TOKEN_FILE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

os.chdir(os.environ["SHADOW"])

from app.services import analysis_history
from app.services import api_tokens

shadow = Path(os.environ["SHADOW"]).resolve()
expected_db = shadow / "data" / "ai-defense-shadow.db"

assert Path(api_tokens.__file__).resolve().is_relative_to(shadow)
assert Path(analysis_history.DB_PATH).resolve() == expected_db

token = Path(os.environ["TOKEN_FILE"]).read_text(
    encoding="ascii"
).strip()

print("DATABASE_IS_SHADOW:", True)

assert api_tokens.verify_token(token, "analyze") is True
print("ANALYZE_SCOPE: PASS")

for scope in ("read", "approve", "recovery"):
    try:
        result = api_tokens.verify_token(token, scope)
    except PermissionError:
        print(f"{scope.upper()}_SCOPE: DENIED_AS_EXPECTED")
    else:
        raise AssertionError(
            f"Unexpected permission result for {scope}: {result}"
        )

assert api_tokens.verify_token("invalid-token", "analyze") is False
print("INVALID_TOKEN_REJECTION: PASS")

assert api_tokens.verify_token(token, "unknown") is False
print("UNKNOWN_SCOPE_REJECTION: PASS")

print("TOKEN_SCOPE_ISOLATION: PASS")
PY
