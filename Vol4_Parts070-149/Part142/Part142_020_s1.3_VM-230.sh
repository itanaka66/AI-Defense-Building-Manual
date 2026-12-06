# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check DB isolation and initialization order in the integration tests
# Changes: none

sed -n '1,90p' /opt/ai-defense-manager/tests/test_approval_integration.py
