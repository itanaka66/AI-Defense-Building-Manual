# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 2: Protecting File Opening at Rotation
# Section: 2.6 Unit Tests for the Function
# Run on: security-core VM 220 (root)
# Script 19 of chapter 2 in this part

python3 - <<'PY'
import importlib.util

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

handle, stat = module.safe_open_current_alert_file()

assert handle is not None
assert stat is not None
assert stat.st_ino > 0
assert not handle.closed

print("NORMAL OPEN: PASS")
print("INODE VALID: PASS")

handle.close()
assert handle.closed
print("HANDLE CLOSE: PASS")
PY
