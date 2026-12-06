python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")

old = """    finally:
        handle.close()

        if connection is not None:
            connection.close()
"""

print("TARGET_COUNT:", source.count(old))
PY
