# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware test
# Changes: only tests/test_approval_integration.py

install -o root -g root -m 644 /var/tmp/test_approval_integration.production.py /opt/ai-defense-manager/tests/test_approval_integration.py
