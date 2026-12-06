# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the test data to represent JSON null correctly
# Changes: only the shadow's tests/test_wazuh_relay_http.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py"); s=p.read_text(); old="            json=None,\n            request=request,\n"; new="            content=b\"null\",\n            headers={\"content-type\": \"application/json\"},\n            request=request,\n"; assert s.count(old)==1, "対象箇所が一意に見つかりません"; p.write_text(s.replace(old,new,1)); print("UPDATED:", p)'
