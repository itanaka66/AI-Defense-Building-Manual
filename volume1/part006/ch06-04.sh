# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.3 Recursive Search as the Collector's User
# Run on: security-core VM 220 (root)
# Script 4 of chapter 6 in this part

sudo -u wazuh-collector /usr/bin/python3 - <<'PY'
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_rotation_test",
    "/tmp/wazuh-collector-rotation-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

current = Path("/var/ossec/logs/alerts/alerts.json")
dated = Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json")
archive = Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz")

for target in (current, dated):
    found = module.find_inode_file(target.stat().st_ino)
    assert found is not None, f"Not found: {target}"
    assert found.stat().st_ino == target.stat().st_ino
    print(f"PASS: discovered inode {target.stat().st_ino}")

if archive.exists():
    found = module.find_inode_file(archive.stat().st_ino)
    assert found is None, f"Compressed archive unexpectedly found: {found}"
    print("PASS: compressed archive excluded")

print("PASS: production-user recursive discovery")
PY
