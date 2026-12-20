# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.3 Applying
# Run on: security-core VM 220 (root)
# Script 11 of chapter 5 in this part

python3 -c 'import yaml; p="/root/ai_defense_merged_internalusers.yml"; d=yaml.safe_load(open(p)); u=d["ai-defense-reader"]; print("USER_PRESENT:", "ai-defense-reader" in d); print("FIELDS:", sorted(u.keys())); print("DESCRIPTION:", u.get("description")); print("HASH_PRESENT:", bool(u.get("hash")))'
