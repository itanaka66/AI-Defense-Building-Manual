# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 30 of chapter 5 in this part

python3 -c 'import yaml; p="/etc/wazuh-indexer/opensearch-security/roles.yml"; d=yaml.safe_load(open(p)); [(print("\n### "+k),print(yaml.safe_dump(d.get(k),sort_keys=False,allow_unicode=True))) for k in ("manage_wazuh_index","security_analytics_read_access")]'
