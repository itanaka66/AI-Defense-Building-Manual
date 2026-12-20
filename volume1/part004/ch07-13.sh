# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.4 Fixing the inode at Rotation
# Run on: security-core VM 220 (root)
# Script 13 of chapter 7 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = '''                if current_stat.st_ino != active_inode:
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
'''

new = '''                if current_stat.st_ino != active_inode:
                    new_handle = ALERT_FILE.open("rb")
                    new_stat = os.fstat(new_handle.fileno())

                    if new_stat.st_ino == active_inode:
                        new_handle.close()
                        time.sleep(POLL_INTERVAL)
                        continue

                    try:
                        save_state(new_stat.st_ino, 0)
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
                    active_inode = new_stat.st_ino
                    discarding = False
                    discard_start = None

                    logging.info("Switched to new alerts.json inode")
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"ERROR: Expected exactly one EOF-rotation block, found {count}"
    )

path.write_text(source.replace(old, new), encoding="utf-8")
print("EOF ROTATION INODE PATCH: PASS")
PY
