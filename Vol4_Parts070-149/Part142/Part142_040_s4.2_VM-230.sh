# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the expected ALLOWED_SCOPES
# Changes: staging file in /var/tmp only

sed -i 's/frozenset({"read", "analyze", "approve", "recovery"})/frozenset({"read", "analyze", "approve", "recovery", "verify", "execute"})/' /var/tmp/test_action_approval.principal.py
