# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.6 Validating the Three Files
# Run on: security-core VM 220 (root)
# Script 13 of chapter 2 in this part

python3 - <<'PY'
import yaml
from pathlib import Path

files = {
    "/root/ai_defense_alerts_read.yml": ("roles", "ai_defense_alerts_read"),
    "/root/ai_defense_alerts_mapping.yml": ("rolesmapping", "ai_defense_alerts_read"),
    "/root/ai_defense_internal_user.yml": ("internalusers", "ai-defense-reader"),
}

for filename, (expected_type, expected_name) in files.items():
    path = Path(filename)
    data = yaml.safe_load(path.read_text())
    assert data["_meta"]["type"] == expected_type
    assert expected_name in data
    assert path.stat().st_mode & 0o077 == 0
    print(f"OK: {path.name}")

role = yaml.safe_load(Path("/root/ai_defense_alerts_read.yml").read_text())
mapping = yaml.safe_load(Path("/root/ai_defense_alerts_mapping.yml").read_text())
user = yaml.safe_load(Path("/root/ai_defense_internal_user.yml").read_text())

assert role["ai_defense_alerts_read"]["index_permissions"][0]["index_patterns"] == ["wazuh-alerts-4.x-*"]
assert role["ai_defense_alerts_read"]["index_permissions"][0]["allowed_actions"] == ["read"]
assert mapping["ai_defense_alerts_read"]["users"] == ["ai-defense-reader"]
assert len(user["ai-defense-reader"]["hash"]) == 60

print("ALL_VALIDATION_OK")
PY
