# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 1: Investigation
# Section: 1.2 The Names of the Alert Indices
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

python3 -c 'import json; d=json.load(open("/etc/filebeat/wazuh-template.json")); print(json.dumps(d.get("index_patterns"),ensure_ascii=False,indent=2))'
