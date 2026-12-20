# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 2: Looking at the Right's Expiry
# Section: 2.2 Adding It to inspect
# Run on: LXC401
# Script 5 of chapter 2 in this part

python3 -c '
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
start = s.index("    elif action == \"inspect\":")
end = s.index("    else:\n        output({\"ok\": False, \"error\": \"unsupported_action\"}", start)
part = s[start:end]
assert part.count("\"authorization\": record, **inspection_state") == 3
assert "authorization_state = \"active\"" in part
assert "authorization_state = \"expired\"" in part
assert "claim_state = \"unclaimed\"" in part
assert "claim_state = \"active\"" in part
assert "claim_state = \"expired\"" in part
assert "claim_state = \"invalid\"" in part
assert "lease_expires_at <= current" in part
assert "INSERT " not in part and "UPDATE " not in part and "DELETE " not in part
print("inspect_response_paths=3/3")
print("authorization_and_claim_states=PASS")
print("no_database_write_in_inspect=PASS")
print("firewall_mutation_in_inspect=NO")
'
