# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.4 Replacing the Call at EOF
# Run on: security-core VM 220 (root)
# Script 13 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/tmp/wazuh-collector-hardening-test.py")
s = p.read_text()

old = '''                    new_handle = ALERT_FILE.open("rb")
                    new_stat = os.fstat(new_handle.fileno())

                    if new_stat.st_ino == active_inode:
                        new_handle.close()
                        time.sleep(POLL_INTERVAL)
                        continue

                    try:
                        save_state(new_stat.st_ino, 0)
'''

new = '''                    new_handle, new_stat = safe_open_current_alert_file()

                    if new_handle is None:
                        time.sleep(POLL_INTERVAL)
                        continue

                    if new_stat.st_ino == active_inode:
                        new_handle.close()
                        time.sleep(POLL_INTERVAL)
                        continue

                    try:
                        save_state(new_stat.st_ino, 0)
'''

if s.count(old) != 1:
    raise SystemExit("ABORT: target block count is not 1")

p.write_text(s.replace(old, new))
print("EOF ROTATION OPEN FIX: PASS")
PY
