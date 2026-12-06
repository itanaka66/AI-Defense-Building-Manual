# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal column to the unit test DB
# Changes: staging file in /var/tmp only

sed -i '/^[[:space:]]*reason TEXT$/a\                actor_principal_id TEXT' /var/tmp/test_action_approval.principal.py
