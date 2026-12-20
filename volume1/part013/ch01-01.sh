# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 1: Investigation
# Section: 1.1 Existing Roles That Read Alerts
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

python3 -c 'import yaml; d=yaml.safe_load(open("/etc/wazuh-indexer/opensearch-security/roles.yml")); [(print("\n### "+k),print(yaml.safe_dump(v,sort_keys=False,allow_unicode=True))) for k,v in d.items() if isinstance(v,dict) and any("wazuh-alerts" in str(x) for x in v.get("index_permissions",[]))]'
