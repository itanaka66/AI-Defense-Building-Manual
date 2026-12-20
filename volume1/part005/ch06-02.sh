# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 6: Comprehensive Tests of Huge Lines and Rotation
# Section: 6.1 Measuring the Skip Positions
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

python3 - <<'PY'
import importlib.util
import io

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

payload = b"A" * (
    m.MAX_ALERT_LINE_BYTES + m.READ_CHUNK_BYTES * 3
) + b"\n"

h = io.BytesIO(payload)

for i in range(6):
    status, _, discarding = m.read_alert_line(
        h,
        discarding=(i > 0),
    )
    print(
        f"step={i + 1}",
        f"status={status}",
        f"discarding={discarding}",
        f"position={h.tell()}",
        f"remaining={len(payload) - h.tell()}",
    )
    if status in ("oversized", "eof"):
        break
PY
