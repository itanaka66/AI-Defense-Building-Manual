# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 1: Improving Shutdown Handling
# Section: 1.2 Fixing the Shutdown Handling
# Run on: security-core VM 220 (root)
# Script 5 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = """    finally:
        handle.close()

        if connection is not None:
            connection.close()
"""

new = """    finally:
        try:
            handle.close()
        except Exception as error:
            logging.error(
                "Alert file close failed: %s",
                type(error).__name__,
            )

        if connection is not None:
            try:
                connection.close()
            except Exception as error:
                logging.error(
                    "PostgreSQL connection close failed: %s",
                    type(error).__name__,
                )
"""

if source.count(old) != 1:
    raise SystemExit("ABORT: target count is not 1")

path.write_text(source.replace(old, new), encoding="utf-8")
print("TEST COPY CLEANUP UPDATED: PASS")
PY
