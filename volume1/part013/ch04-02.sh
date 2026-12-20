# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.2 Are All Existing Entries Still There?
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

python3 - <<'PY'
import json
import subprocess
import yaml
from pathlib import Path

base = "https://127.0.0.1:9200/_plugins/_security/api"
cert = "/etc/wazuh-indexer/certs/admin.pem"
key = "/etc/wazuh-indexer/certs/admin-key.pem"
ca = "/etc/wazuh-indexer/certs/root-ca.pem"
backup = Path("/root/wazuh-security-backup-20261120-120052")

checks = [
    ("roles", "roles.yml"),
    ("rolesmapping", "roles_mapping.yml"),
    ("internalusers", "internal_users.yml"),
]

for api_name, backup_name in checks:
    original = yaml.safe_load((backup / backup_name).read_text())
    result = subprocess.run(
        ["curl", "-fsS", "--cacert", ca, "--cert", cert, "--key", key,
         f"{base}/{api_name}"],
        capture_output=True, text=True, check=True
    )
    current = json.loads(result.stdout)
    expected = set(original) - {"_meta"}
    missing = expected - set(current)
    print(
        f"{api_name}: backup_entries={len(expected)}; "
        f"current_entries={len(current)}; "
        f"missing_entries={len(missing)}"
    )
    if missing:
        print("MISSING:", ", ".join(sorted(missing)))
        raise SystemExit("PRESERVATION_CHECK_FAILED")

print("ALL_BACKUP_ENTRIES_PRESERVED")
PY
