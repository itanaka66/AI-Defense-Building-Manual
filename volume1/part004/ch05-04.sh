# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.2 Detecting Rotation at EOF
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''            if status == "eof":
                if discarding:
                    time.sleep(POLL_INTERVAL)
                    continue

                try:
                    current_stat = ALERT_FILE.stat()
                except FileNotFoundError:
                    time.sleep(POLL_INTERVAL)
                    continue

                if current_stat.st_ino != active_inode:
                    handle.close()
                    handle = ALERT_FILE.open("rb")
                    active_inode = current_stat.st_ino

                    save_state(active_inode, 0)
                    logging.info("Switched to new alerts.json inode")

                time.sleep(POLL_INTERVAL)
                continue
'''

new = '''            if status == "eof":
                try:
                    current_stat = ALERT_FILE.stat()
                except FileNotFoundError:
                    time.sleep(POLL_INTERVAL)
                    continue

                if current_stat.st_ino != active_inode:
                    new_handle = ALERT_FILE.open("rb")
                    try:
                        save_state(current_stat.st_ino, 0)
                    except Exception as error:
                        new_handle.close()
                        logging.error(
                            "State save failed during rotation: %s",
                            type(error).__name__,
                        )
                        time.sleep(POLL_INTERVAL)
                        continue

                    if discarding:
                        logging.warning(
                            "Incomplete oversized line discarded at rotation"
                        )

                    handle.close()
                    handle = new_handle
                    active_inode = current_stat.st_ino
                    discarding = False
                    discard_start = None

                    logging.info("Switched to new alerts.json inode")

                time.sleep(POLL_INTERVAL)
                continue
'''

count = source.count(old)
if count != 1:
    raise SystemExit(f"Expected exactly one EOF block, found {count}")

path.write_text(source.replace(old, new), encoding="utf-8")
print("EOF rotation handling updated")
PY

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py
