# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 2: Looking at the Right's Expiry
# Section: 2.3 Classification Tests
# Run on: LXC401
# Script 6 of chapter 2 in this part

python3 -c '
from pathlib import Path
import textwrap

source = Path("/usr/local/libexec/firewall-executor").read_text()
start = source.index("        current = int(__import__(\"time\").time())")
end = source.index("        try:\n            result = subprocess.run", start)
snippet = source[start:end]
snippet = snippet.replace("current = int(__import__(\"time\").time())", "current = test_now")
snippet = textwrap.dedent(snippet)

cases = [
    ("authorization_expired", {"status":"expired","expires_at":2000,"claim":None}, ("expired","unclaimed")),
    ("no_claim", {"status":"authorized","expires_at":2000,"claim":None}, ("active","unclaimed")),
    ("active_claim", {"status":"authorized","expires_at":2000,"claim":{"claimed_at":990,"lease_expires_at":1030}}, ("active","active")),
    ("expired_claim", {"status":"authorized","expires_at":2000,"claim":{"claimed_at":900,"lease_expires_at":950}}, ("active","expired")),
    ("invalid_claim", {"status":"authorized","expires_at":2000,"claim":{"claimed_at":1100,"lease_expires_at":1050}}, ("active","invalid")),
    ("unknown_authorization", {"status":"revoked","expires_at":2000,"claim":None}, ("invalid","unclaimed")),
]

for name, record, expected in cases:
    scope = {"record": record, "test_now": 1000}
    exec(snippet, scope)
    actual = (scope["authorization_state"], scope["claim_state"])
    assert actual == expected, (name, actual, expected)
    print(name + "=PASS")

print("tested_source=EXACT_INSPECT_CLASSIFIER")
print("production_db_touched=NO")
print("firewall_mutated=NO")
'
