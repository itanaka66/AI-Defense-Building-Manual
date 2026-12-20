# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 3: Tests for Mismatched Authorizations
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("tests/test_firewall_authorization_outbox.py")
s = p.read_text()
old = """        marker = "," + q + "signature" + q + ":"
        token = token.replace(marker, "," + q + "payload" + q + ":{}" + marker, 1)
"""
new = """        marker = ",\\\"signature\\\":"
        token = token.replace(marker, ",\\\"payload\\\":{}" + marker, 1)
"""
assert old in s
p.write_text(s.replace(old, new, 1))
print("FIXED: duplicate-key fixture uses local string literals")
'
