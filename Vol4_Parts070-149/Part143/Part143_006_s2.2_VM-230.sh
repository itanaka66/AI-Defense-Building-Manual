# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that the test files match and their permissions
# Changes: none

cmp /opt/ai-defense-manager/tests/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/tests/test_action_approval.py
