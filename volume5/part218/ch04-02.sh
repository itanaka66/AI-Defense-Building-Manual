# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 4: The prefix Container
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
s = p.read_text()
old = '            prefix = values[0].get("prefix")\n            if not isinstance(prefix, dict) or set(prefix) != {"addr", "len"}:\n'
new = '            if set(values[0]) != {"prefix"}:\n                return False\n            prefix = values[0]["prefix"]\n            if not isinstance(prefix, dict) or set(prefix) != {"addr", "len"}:\n'
assert s.count(old) == 1, "expected unique patch target"
p.write_text(s.replace(old, new, 1))
print("PREFIX_CONTAINER_STRICTNESS_PATCHED")
PY
