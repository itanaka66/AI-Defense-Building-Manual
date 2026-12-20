# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 3: Tests for the Relay Communication
# Section: 3.1 Creating the Tests
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the test data to represent JSON null correctly
# Changes: only the shadow's tests/test_wazuh_relay_http.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py"); s=p.read_text(); old="            json=None,\n            request=request,\n"; new="            content=b\"null\",\n            headers={\"content-type\": \"application/json\"},\n            request=request,\n"; assert s.count(old)==1, "Target location not found uniquely"; p.write_text(s.replace(old,new,1)); print("UPDATED:", p)'
