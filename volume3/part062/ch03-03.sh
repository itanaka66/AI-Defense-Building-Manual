# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 3: Creating the FSS Keys
# Section: 3.2 Checking the Key Format
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: FSS VERIFICATION KEY FORMAT RECHECK ====="

python3 - <<'PY'
from pathlib import Path
import base64
import re

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

print("FILE_SIZE=", len(data))
print("ASCII_ONLY=", all(b < 128 for b in data))
print("TRAILING_NEWLINE=", data.endswith(b"\n"))

try:
    value = data.decode("ascii").strip()
    print("CHARACTER_COUNT=", len(value))
    print("BASE64URL_CHARSET=",
          bool(re.fullmatch(r"[A-Za-z0-9_-]+", value)))

    padded = value + "=" * ((4 - len(value) % 4) % 4)
    decoded = base64.urlsafe_b64decode(padded)

    print("DECODED_LENGTH=", len(decoded))
    print("BASE64URL_FORMAT=",
          "PASS" if len(decoded) == 32 else "FAIL")
except Exception:
    print("BASE64URL_FORMAT=FAIL")

print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- FSS secret file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/log/journal/*/fss

echo
echo "--- Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "KEY_REGENERATED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
