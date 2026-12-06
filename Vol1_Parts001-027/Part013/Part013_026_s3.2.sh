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
