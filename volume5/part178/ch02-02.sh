# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 2: The State-Changing Function
# Section: 2.1 Adding the Function
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -m py_compile app/services/firewall_lifecycle.py && printf 'PY_COMPILE_EXIT=%s\n' "$?" && grep -n '^class FirewallLifecycleError\|^class \|^def initialize_schema\|^def create_lifecycle\|^def transition_lifecycle' app/services/firewall_lifecycle.py && sed -n '1,100p' tests/test_firewall_lifecycle.py
