# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.3 Stability After Startup and Keeping Up with Reading
# Run on: security-core VM 220 (root)
# Script 5 of chapter 10 in this part

echo "=== COLLECTOR READ POSITION ==="

sudo -u wazuh-collector /usr/bin/python3 - <<'PY'
import importlib.util
import importlib.machinery
import os

path = "/usr/local/lib/wazuh-collector/collector.py"
loader = importlib.machinery.SourceFileLoader("collector_check", path)
spec = importlib.util.spec_from_loader(loader.name, loader)
m = importlib.util.module_from_spec(spec)
loader.exec_module(m)

state = m.load_state()
assert state is not None, "state missing"

saved_inode, saved_offset = state
current = os.stat(m.ALERT_FILE)

print("saved_inode:", saved_inode)
print("current_inode:", current.st_ino)
print("saved_offset:", saved_offset)
print("current_file_size:", current.st_size)

if saved_inode == current.st_ino:
    print("unread_bytes:", max(0, current.st_size - saved_offset))
    print("PASS: state refers to current alerts.json")
else:
    print("NOTICE: state refers to a rotated file")
PY

echo
echo "=== LOGS SINCE CURRENT START ==="
journalctl -u wazuh-collector.service \
  --since "2026-11-18 15:31:53 UTC" \
  --no-pager
