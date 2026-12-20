# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.6 Unit Tests for the Function
# Run on: security-core VM 220 (root)
# Script 17 of chapter 2 in this part

python3 - <<'PY'
import importlib.util
from unittest.mock import patch
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with patch.object(
    Path,
    "open",
    side_effect=PermissionError("test"),
):
    handle, stat = module.safe_open_current_alert_file()

assert handle is None
assert stat is None

print("OPEN FAILURE HANDLING: PASS")
PY
