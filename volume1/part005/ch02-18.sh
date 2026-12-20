# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.6 Unit Tests for the Function
# Run on: security-core VM 220 (root)
# Script 18 of chapter 2 in this part

python3 - <<'PY'
import importlib.util
from pathlib import Path
from unittest.mock import patch, MagicMock

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

fake_handle = MagicMock()
fake_handle.fileno.return_value = 99

with patch.object(Path, "open", return_value=fake_handle), \
     patch.object(module.os, "fstat", side_effect=OSError("test")):

    handle, stat = module.safe_open_current_alert_file()

assert handle is None
assert stat is None
fake_handle.close.assert_called_once()

print("FSTAT FAILURE HANDLING: PASS")
print("HANDLE CLOSED: PASS")
PY
