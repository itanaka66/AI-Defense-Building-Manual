# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fit the unknown proposal test to the current function signature
# Changes: staging file in /var/tmp only

sed -i 's/decide_action(str(uuid4()), "approved", "a" \* 32)/decide_action(str(uuid4()), "approved", "a" * 32, "approval-operator")/' /var/tmp/test_action_approval.principal.py
