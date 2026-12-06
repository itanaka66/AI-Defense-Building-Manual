python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")

for number, line in enumerate(
    path.read_text(encoding="utf-8").splitlines(),
    start=1,
):
    if 125 <= number <= 134:
        print(number, repr(line))
PY
