# Run on: ai-defense-manager VM
# Run as: root
# Purpose: reduce the duplicated JSON response format check to one
# Changes: only the shadow's wazuh_relay.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py"); s=p.read_text(); block="        if not isinstance(payload, dict):\n            raise WazuhRelayError(\"Relay returned an invalid response\")\n\n        if not isinstance(payload, dict):\n            raise WazuhRelayError(\"Relay returned an invalid response\")\n"; assert s.count(block)==1, "重複ブロックが一意に見つかりません"; p.write_text(s.replace(block, block.split("\n\n        if not",1)[0]+"\n",1)); print("UPDATED:", p)'
