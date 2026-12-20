# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 3: Applying to the Indexer
# Section: 3.3 Creating the Merged Files
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

python3 - <<'PY'
import copy
import stat
import yaml
from pathlib import Path

backup = Path("/root/wazuh-security-backup-20261120-120052")

specs = [
    ("roles.yml", "roles.yml", "/root/ai_defense_alerts_read.yml",
     "ai_defense_alerts_read"),
    ("roles_mapping.yml", "rolesmapping.yml",
     "/root/ai_defense_alerts_mapping.yml", "ai_defense_alerts_read"),
    ("internal_users.yml", "internalusers.yml",
     "/root/ai_defense_internal_user.yml", "ai-defense-reader"),
]

for source_name, output_name, addition_name, new_key in specs:
    source = backup / source_name
    addition = Path(addition_name)
    output = Path("/root/ai_defense_merged_" + output_name)

    original = yaml.safe_load(source.read_text())
    extra = yaml.safe_load(addition.read_text())

    assert "_meta" in original and "_meta" in extra
    assert new_key not in original, f"{new_key} already exists in backup"
    merged = copy.deepcopy(original)
    merged[new_key] = extra[new_key]

    output.write_text(yaml.safe_dump(
        merged, sort_keys=False, allow_unicode=True
    ))
    output.chmod(0o600)

    check = yaml.safe_load(output.read_text())
    assert set(check) == set(original) | {new_key}
    assert check["_meta"] == original["_meta"]
    assert stat.S_IMODE(output.stat().st_mode) == 0o600

    print(
        f"CREATED: {output.name}; "
        f"original_entries={len(original)-1}; "
        f"merged_entries={len(check)-1}; "
        f"new_entry={new_key}; mode=600"
    )

print("MERGED_CONFIGS_VALIDATED")
PY
