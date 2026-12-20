# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 1: Preparing the Test Authorizations
# Section: 1.1 Outbox Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox.py"); s=p.read_text(); s=s.replace("import sqlite3\nimport unittest\n", "import hashlib\nimport json\nimport sqlite3\nimport unittest\n"); marker="\n\nclass TestFirewallAuthorizationOutbox(unittest.TestCase):"; helper="\n\ndef make_token(operation_id, jti):\n    payload = {\"operation_id\": operation_id, \"jti\": jti, \"token_expires_at\": 2000000000, \"block_expires_at\": 1797033900}\n    canonical = json.dumps(payload, sort_keys=True, separators=(\",\", \":\"), ensure_ascii=False, allow_nan=False).encode(\"utf-8\")\n    token = json.dumps({\"payload\": payload, \"signature\": \"test-signature\"}, sort_keys=True, separators=(\",\", \":\"), ensure_ascii=False)\n    return token, hashlib.sha256(canonical).hexdigest()\n"; assert marker in s and "def make_token(" not in s; p.write_text(s.replace(marker, helper+marker))'
