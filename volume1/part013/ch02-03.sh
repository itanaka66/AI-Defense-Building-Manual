# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.2 The Role
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

python3 -c 'import yaml; p="/root/ai_defense_alerts_read.yml"; d=yaml.safe_load(open(p)); r=d["ai_defense_alerts_read"]; assert d["_meta"]["type"]=="roles"; assert r["index_permissions"][0]["index_patterns"]==["wazuh-alerts-4.x-*"]; assert r["index_permissions"][0]["allowed_actions"]==["read"]; assert r["cluster_permissions"]==[]; print("YAML_OK"); print("INDEX_PATTERN:",r["index_permissions"][0]["index_patterns"]); print("ALLOWED_ACTIONS:",r["index_permissions"][0]["allowed_actions"]); print("CLUSTER_PERMISSIONS:",r["cluster_permissions"])'
