# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 5: Searching the Per-Day Directories Recursively
# Section: 5.4 Checking in the Real Environment Without Permissions
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

sudo -u wazuh-collector /usr/bin/python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-rotation-test.py"

spec = importlib.util.spec_from_file_location(
    "collector_rotation_test",
    path,
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

try:
    result = module.find_inode_file(-1)
except PermissionError:
    print("PASS: real directory traversal denied safely")
except OSError as error:
    print("PASS: filesystem error propagated:", type(error).__name__)
else:
    raise AssertionError(
        f"Expected traversal denial, got result={result!r}"
    )
PY

echo
echo "=== PRODUCTION SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
