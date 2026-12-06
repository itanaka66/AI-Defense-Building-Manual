# Run on: ai-defense-manager VM
# Run as: root
# Purpose: explicitly validate the Wazuh relay JSON response format
# Changes: only the shadow's wazuh_relay.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py"); s=p.read_text(); old="        alerts = payload.get(\"alerts\")\n        if not isinstance(alerts, list):\n"; new="        if not isinstance(payload, dict):\n            raise WazuhRelayError(\"Relay returned an invalid response\")\n\n        alerts = payload.get(\"alerts\")\n        if not isinstance(alerts, list):\n"; assert s.count(old)==1, "対象箇所が一意に見つかりません"; p.write_text(s.replace(old,new,1)); print("UPDATED:", p)'
