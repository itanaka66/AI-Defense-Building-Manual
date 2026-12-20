# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.6 Configuration Files and Backups
# Run on: VM 220
# Script 15 of chapter 3 in this part

python3 - <<'PY'
import yaml
from pathlib import Path

base = Path("/etc/wazuh-indexer/internalusers-backup")

for path in sorted(base.glob("internal_users_*.yml.bkp")):
    with path.open(encoding="utf-8") as f:
        users = yaml.safe_load(f) or {}

    user = users.get("ai-defense-reader")
    print(f"\nFILE: {path.name}")
    print("USER_FOUND:", user is not None)

    if user is not None:
        for key in ("reserved", "hidden", "backend_roles", "attributes"):
            if key in user:
                print(f"{key}: {user[key]}")
        print("PASSWORD_HASH_PRESENT:", "hash" in user)
PY
