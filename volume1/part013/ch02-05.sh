# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.3 The Role Mapping
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

python3 -c 'import yaml; p="/root/ai_defense_alerts_mapping.yml"; d=yaml.safe_load(open(p)); r=d["ai_defense_alerts_read"]; assert d["_meta"]["type"]=="rolesmapping"; assert r["users"]==["ai-defense-reader"]; assert r["backend_roles"]==[]; assert r["hosts"]==[]; print("MAPPING_YAML_OK"); print("ROLE: ai_defense_alerts_read"); print("USER:",r["users"][0])'
