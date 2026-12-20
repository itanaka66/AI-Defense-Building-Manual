# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 2: The State-Changing Function
# Section: 2.1 Adding the Function
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c "$(cat <<'PY'
from pathlib import Path
p = Path("app/services/firewall_lifecycle.py")
s = p.read_text()
needle = '\n\nclass FirewallLifecycleError(Exception):\n    pass\n'
if s.count(needle) != 2:
    raise SystemExit("ABORT: expected exactly two duplicate class definitions")
first = s.find(needle)
second = s.find(needle, first + len(needle))
s = s[:second] + s[second + len(needle):]
p.write_text(s)
print("REMOVED_DUPLICATE_EXCEPTION")
print("CLASS_DEFINITIONS", s.count("class FirewallLifecycleError"))
PY
)" && python3 -m py_compile app/services/firewall_lifecycle.py && grep -n '^class FirewallLifecycleError\|^def create_lifecycle\|^def transition_lifecycle' app/services/firewall_lifecycle.py
