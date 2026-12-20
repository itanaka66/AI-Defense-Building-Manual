# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 2: Expiry Boundaries
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
from pathlib import Path
import textwrap

source = Path("/usr/local/libexec/firewall-executor").read_text().splitlines()
start = next(i for i, line in enumerate(source) if line.strip() == "current = int(__import__(\"time\").time())")
end = next(i for i in range(start, len(source)) if source[i].strip().startswith("inspection_state ="))
lines = source[start:end]
assert len(lines) >= 20, "classifier_source_too_short"
code = textwrap.dedent("\n".join(lines))
code = code.replace("current = int(__import__(\"time\").time())", "current = 1000")
function_source = "def classify(record):\n" + textwrap.indent(code, "    ") + "\n    return authorization_state, claim_state\n"
env = {}
exec(compile(function_source, "<exact-inspect-classifier>", "exec"), env)
classify = env["classify"]

cases = [
("authorization_active_claim_active", {"status":"authorized","expires_at":1001,"claim":{"claimed_at":999,"lease_expires_at":1001}}, ("active","active")),
("authorization_expiry_boundary", {"status":"authorized","expires_at":1000,"claim":None}, ("expired","unclaimed")),
("authorization_status_expired", {"status":"expired","expires_at":1100,"claim":None}, ("expired","unclaimed")),
("claim_expiry_boundary", {"status":"authorized","expires_at":1100,"claim":{"claimed_at":999,"lease_expires_at":1000}}, ("active","expired")),
("claim_future_timestamp", {"status":"authorized","expires_at":1100,"claim":{"claimed_at":1001,"lease_expires_at":1002}}, ("active","invalid")),
("claim_nonpositive_lease", {"status":"authorized","expires_at":1100,"claim":{"claimed_at":999,"lease_expires_at":999}}, ("active","invalid")),
("claim_boolean_timestamp", {"status":"authorized","expires_at":1100,"claim":{"claimed_at":True,"lease_expires_at":1001}}, ("active","invalid")),
("claim_non_dict", {"status":"authorized","expires_at":1100,"claim":[]}, ("active","invalid")),
("authorization_invalid_status", {"status":"active","expires_at":1100,"claim":None}, ("invalid","unclaimed")),
]
for name, record, expected in cases:
    actual = classify(record)
    assert actual == expected, (name, actual, expected)
    print(name + "=PASS")
print("tested_source=EXACT_INSPECT_CLASSIFIER")
print("production_db_touched=NO")
print("firewall_mutated=NO")
'
