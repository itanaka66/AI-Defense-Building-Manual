# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the authentication and DB setup of the existing Recovery API test
# Changes: none

sed -n '1,220p' /opt/ai-defense-manager/tests/test_recovery_api.py
