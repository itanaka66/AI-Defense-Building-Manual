# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check differences in the main tests between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_approval_integration.py /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py
