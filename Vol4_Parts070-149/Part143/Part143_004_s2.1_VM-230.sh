# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the structure of the old test and its overlap with the principal-aware test
# Changes: none

grep -n '^    def test_' /opt/ai-defense-manager/tests/test_action_approval.py /opt/ai-defense-manager/tests/test_action_approval_principal.py
