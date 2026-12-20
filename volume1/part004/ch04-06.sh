# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 4: Building It into the Reading Loop
# Section: 4.2 The New Reading Loop
# Run on: security-core VM 220 (root)
# Script 6 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

start = source.index("def run():")
end = source.index('\n\nif __name__ == "__main__":', start)

new_run = '''def run():
    logging.info("Wazuh alert collector starting")

    state = load_state()
    handle, active_inode = open_initial_file(state)

    connection = None
    discarding = False
    discard_start = None

    try:
        while True:
            line_start = handle.tell()

            status, line, _ = read_alert_line(
                handle,
                discarding=discarding,
            )

            if status == "line":
                if connection is None or connection.closed:
                    try:
                        connection = psycopg.connect(**DB_CONFIG)
                        logging.info("PostgreSQL connection established")
                    except Exception as error:
                        handle.seek(line_start)
                        logging.error(
                            "PostgreSQL connection failed: %s",
                            type(error).__name__,
                        )
                        time.sleep(5)
                        continue

                try:
                    process_line(connection, line)
                    save_state(active_inode, handle.tell())
                except Exception as error:
                    handle.seek(line_start)
                    logging.error(
                        "Alert processing failed: %s",
                        type(error).__name__,
                    )

                    try:
                        connection.close()
                    except Exception:
                        pass

                    connection = None
                    time.sleep(5)

                continue

            if status == "incomplete":
                handle.seek(line_start)
                time.sleep(POLL_INTERVAL)
                continue

            if status == "discarding":
                if not discarding:
                    discard_start = line_start
                    logging.warning(
                        "Oversized alert line detected; discarding"
                    )

                discarding = True
                time.sleep(POLL_INTERVAL)
                continue

            if status == "oversized":
                if discard_start is None:
                    discard_start = line_start

                try:
                    save_state(active_inode, handle.tell())
                    logging.warning("Oversized alert line skipped")
                    discarding = False
                    discard_start = None
                except Exception as error:
                    logging.error(
                        "State save failed after oversized line: %s",
                        type(error).__name__,
                    )
                    handle.seek(discard_start)
                    discarding = False
                    discard_start = None
                    time.sleep(POLL_INTERVAL)

                continue

            if status == "eof":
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

    finally:
        handle.close()

        if connection is not None:
            connection.close()
'''

path.write_text(
    source[:start] + new_run + source[end:],
    encoding="utf-8",
)

print("DB-independent oversized-line handling applied")
PY

python3 -m py_compile \
  /tmp/wazuh-collector-hardening-test.py \
  && echo "Python syntax: PASS"
