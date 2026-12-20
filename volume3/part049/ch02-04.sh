# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 2: Fixing the Relay
# Section: 2.4 Checking the Diff
# Run on: VM 220
# Script 4 of chapter 2 in this part

echo "===== AI DEFENSE RELAY: POST-PATCH REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Source diff ---"
diff -u \
  /var/backups/ai-defense-relay/20261123-044701/relay.py \
  relay.py
DIFF_STATUS=$?
echo "DIFF_EXIT=$DIFF_STATUS"

echo
echo "--- Allowlist ---"
sed -n '19,115p' relay.py

echo
echo "--- Response filtering ---"
sed -n '205,240p' relay.py

echo
echo "--- Syntax check ---"
python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
compile(source, str(path), "exec")
print("SYNTAX=PASS")
PY

echo
echo "--- File metadata and hashes ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' relay.py
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
