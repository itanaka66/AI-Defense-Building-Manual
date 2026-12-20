# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 232 — Chapter 1: Rolling Back Registration Together
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_firewall_authorization_transport_integration.py")
source = path.read_text()
old = "        claim_result = claim_transport.send_pending_claims()\n"
new = (
    "        with patch.object(claim_transport.time, "
    '"time", return_value=2000000001):\n'
    "            claim_result = claim_transport.send_pending_claims()\n"
)
if source.count(old) != 1:
    raise SystemExit("EXPECTED_SINGLE_TARGET_NOT_FOUND")
path.write_text(source.replace(old, new))
print("CLAIM_INTEGRATION_CLOCK_FIXED")
PY
