# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 3: Applying to the Indexer
# Section: 3.2 Checking the Backup Contents
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import yaml
from pathlib import Path

p = Path("/root/wazuh-security-backup-20261120-120052/roles.yml")
data = yaml.safe_load(p.read_text())
print("BACKUP_ROLES:")
for name in sorted(data):
    if name != "_meta":
        print(" ", name)
PY
