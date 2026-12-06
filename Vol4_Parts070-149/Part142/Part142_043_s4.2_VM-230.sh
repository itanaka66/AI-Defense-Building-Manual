# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the SQL syntax of the audit_logs definition
# Changes: staging file in /var/tmp only

sed -i '/^[[:space:]]*reason TEXT$/s/$/,/' /var/tmp/test_action_approval_principal.py
