# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.5 The User
# Run on: security-core VM 220 (root)
# Script 12 of chapter 2 in this part

python3 - <<'PY'
import yaml
from pathlib import Path

password_hash = Path("/root/ai-defense-reader.hash").read_text().strip()
assert len(password_hash) == 60 and password_hash.startswith("$2")

config = {
    "_meta": {"type": "internalusers", "config_version": 2},
    "ai-defense-reader": {
        "hash": password_hash,
        "reserved": False,
        "backend_roles": [],
        "description": "Read-only access to Wazuh alert indices for AI Defense Manager"
    }
}

path = Path("/root/ai_defense_internal_user.yml")
path.write_text(yaml.safe_dump(config, sort_keys=False))
path.chmod(0o600)
print("INTERNAL_USER_FILE_CREATED")
print("USERNAME: ai-defense-reader")
print("HASH_FORMAT: bcrypt")
print("FILE_MODE: 600")
PY
