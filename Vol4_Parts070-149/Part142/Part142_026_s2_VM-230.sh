# Run on: ai-defense-manager VM
# Run as: root
# Purpose: review the difference from the production test
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_approval_integration.py /var/tmp/test_approval_integration.production.py
