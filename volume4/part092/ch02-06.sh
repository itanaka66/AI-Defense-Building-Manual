# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.4 Checking Production and the Full Test Suite
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== SMTP ENABLED VALUE ====="
 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

env = Path("/etc/ai-defense-manager/smtp.env")
value = None
for line in env.read_text().splitlines():
    if line.startswith("AIDM_SMTP_ENABLED="):
        value = line.split("=", 1)[1].strip().lower()
        break

print("SMTP_ENABLED:", value if value in ("true", "false") else "UNSET_OR_INVALID")
PY

echo
echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1
TEST_RC=${PIPESTATUS[0]}
echo
echo "FULL_TEST_EXIT_CODE=$TEST_RC"
exit "$TEST_RC"
