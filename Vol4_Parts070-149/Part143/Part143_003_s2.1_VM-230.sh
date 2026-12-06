# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the old Action Approval test and the backup
# Changes: none

stat -c '%U:%G %a %n' /opt/ai-defense-manager/tests/test_action_approval.py /opt/ai-defense-manager/tests/test_action_approval.py.pre-principal /opt/ai-defense-manager/tests/test_action_approval_principal.py
