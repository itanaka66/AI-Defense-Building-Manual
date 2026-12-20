# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.2 Adding a Function That Opens the File Safely
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

marker = "\ndef read_alert_line(handle, discarding=False):\n"

addition = '''

def safe_open_current_alert_file():
    handle = None

    try:
        handle = ALERT_FILE.open("rb")
        actual_stat = os.fstat(handle.fileno())
        return handle, actual_stat

    except OSError as error:
        if handle is not None:
            try:
                handle.close()
            except OSError as close_error:
                logging.error(
                    "Failed to close alert file after open error: %s",
                    type(close_error).__name__,
                )

        logging.error(
            "Failed to open current alert file: %s",
            type(error).__name__,
        )
        return None, None

'''

if source.count(marker) != 1:
    raise SystemExit("ABORT: insertion marker count is not 1")

if "def safe_open_current_alert_file(" in source:
    raise SystemExit("ABORT: function already exists")

path.write_text(
    source.replace(marker, addition + marker),
    encoding="utf-8",
)

print("SAFE OPEN FUNCTION ADDED: PASS")
PY
