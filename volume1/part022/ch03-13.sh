# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.6 Configuration Files and Backups
# Run on: VM 220
# Script 13 of chapter 3 in this part

python3 - <<'PY'
import yaml

path = "/etc/wazuh-indexer/opensearch-security/internal_users.yml"

with open(path, encoding="utf-8") as f:
    users = yaml.safe_load(f)

user = users.get("ai-defense-reader")

if user is None:
    print("DISK_USER_DEFINITION: NOT_FOUND")
else:
    print("DISK_USER_DEFINITION: FOUND")
    for key in ("reserved", "hidden", "backend_roles", "attributes"):
        if key in user:
            print(f"{key}: {user[key]}")
    print("PASSWORD_FIELD: PRESENT" if "hash" in user else "PASSWORD_FIELD: ABSENT")
PY
