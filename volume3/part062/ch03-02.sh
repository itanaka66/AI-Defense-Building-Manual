# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 3: Creating the FSS Keys
# Section: 3.2 Checking the Key Format
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230: FSS KEY GENERATION VERIFICATION ====="

echo
echo "--- 1. Verification key format (content hidden) ---"
python3 - <<'PY'
from pathlib import Path
import base64

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

try:
    text = data.decode("ascii").strip()
    decoded = base64.b64decode(text, validate=True)
    valid = (
        len(data) == 44
        and len(text) == 43
        and len(decoded) == 32
    )
except Exception:
    valid = False

print("VERIFICATION_KEY_FORMAT=" + ("PASS" if valid else "FAIL"))
print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- 2. Sanitized setup diagnostics ---"
sed -E 's/[A-Za-z0-9+\/=_-]{24,}/[REDACTED]/g' \
  /root/fss-setup-diagnostics-20261124.txt

echo
echo "--- 3. FSS secret file metadata ---"
stat -c '%A %a %U:%G %s bytes %n' \
  /var/log/journal/*/fss

echo
echo "--- 4. Journal header sealing indicators ---"
journalctl --header --no-pager 2>/dev/null |
  grep -E '^(File path:|State:|Tag objects:)' |
  head -45

echo
echo "--- 5. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "FSS_SECRET_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
