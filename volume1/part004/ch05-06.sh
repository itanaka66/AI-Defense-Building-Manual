# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 5: Not Leaving Data Unread at Rotation
# Section: 5.3 Detecting Rotation on an Incomplete Line
# Run on: security-core VM 220 (root)
# Script 6 of chapter 5 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''            if status == "incomplete":
                handle.seek(line_start)
                time.sleep(POLL_INTERVAL)
                continue
'''

new = '''            if status == "incomplete":
                try:
                    current_stat = ALERT_FILE.stat()
                except FileNotFoundError:
                    handle.seek(line_start)
                    time.sleep(POLL_INTERVAL)
                    continue

                if current_stat.st_ino != active_inode:
                    new_handle = ALERT_FILE.open("rb")
                    try:
                        save_state(current_stat.st_ino, 0)
                    except Exception as error:
                        new_handle.close()
                        handle.seek(line_start)
                        logging.error(
                            "State save failed during incomplete-line rotation: %s",
                            type(error).__name__,
                        )
                        time.sleep(POLL_INTERVAL)
                        continue

                    logging.warning(
                        "Incomplete alert line discarded at rotation"
                    )
                    handle.close()
                    handle = new_handle
                    active_inode = current_stat.st_ino
                    discarding = False
                    discard_start = None
                    logging.info("Switched to new alerts.json inode")
                else:
                    handle.seek(line_start)

                time.sleep(POLL_INTERVAL)
                continue
'''

if source.count(old) != 1:
    raise SystemExit("Expected exactly one incomplete block")

path.write_text(source.replace(old, new), encoding="utf-8")
print("Incomplete-line rotation handling updated")
PY
