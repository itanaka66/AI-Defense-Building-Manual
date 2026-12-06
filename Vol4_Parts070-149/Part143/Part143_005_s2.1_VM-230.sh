# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware test to the standard file
# Changes: test file only. The old-version backup is kept

install -o root -g root -m 644 /opt/ai-defense-manager/tests/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval.py
