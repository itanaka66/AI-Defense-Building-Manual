# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 1: Investigation
# Section: 1.3 Existing Role Mappings and Users
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

python3 -c 'import yaml; d=yaml.safe_load(open("/etc/wazuh-indexer/opensearch-security/roles_mapping.yml")); [(print("\n### "+k),print(yaml.safe_dump({x:v.get(x) for x in ("reserved","backend_roles","hosts","users") if x in v},sort_keys=False,allow_unicode=True))) for k,v in d.items() if isinstance(v,dict)]'
