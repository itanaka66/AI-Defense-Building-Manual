# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 97 — Chapter 3: Reissuing the Token in the Shadow DB
# Run on: VM 230
# Script 1 of chapter 3 in this part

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

shadow = Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

from app.services import analysis_history
from app.services import api_tokens

expected_db = shadow / "data" / "ai-defense-shadow.db"
actual_db = Path(analysis_history.DB_PATH).resolve()
module_path = Path(api_tokens.__file__).resolve()

print("TOKEN_MODULE:", module_path)
print("TOKEN_DATABASE:", actual_db)

if not module_path.is_relative_to(shadow):
    raise SystemExit("ABORT: token module is not from shadow directory")

if actual_db != expected_db:
    raise SystemExit("ABORT: token database is not the shadow database")

token_id, plaintext = api_tokens.issue_token(
    name="isolated-http-report-test",
    scopes={"analyze"},
    expires_in_days=1,
    actor="isolated-test",
)

token_path = Path(os.environ["TOKEN_FILE"])
token_path.write_text(plaintext, encoding="ascii")
token_path.chmod(0o600)

if token_path.stat().st_uid != os.getuid():
    raise SystemExit("ABORT: token file owner mismatch")

if not api_tokens.verify_token(plaintext, "analyze"):
    raise SystemExit("ABORT: newly issued token verification failed")

print("ISSUED_TOKEN_ID:", token_id)
print("TOKEN_SCOPE: analyze")
print("TOKEN_FILE_OWNER_UID:", token_path.stat().st_uid)
print("TOKEN_FILE_MODE:", oct(token_path.stat().st_mode & 0o777))
print("SHADOW_TOKEN_ISSUANCE: PASS")
PY
