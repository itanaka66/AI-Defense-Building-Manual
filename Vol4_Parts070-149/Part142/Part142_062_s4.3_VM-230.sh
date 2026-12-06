# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal-aware approval tests to the production tests
# Changes: only creates tests/test_action_approval_principal.py

install -o root -g root -m 644 /var/tmp/test_action_approval_principal.py /opt/ai-defense-manager/tests/test_action_approval_principal.py
