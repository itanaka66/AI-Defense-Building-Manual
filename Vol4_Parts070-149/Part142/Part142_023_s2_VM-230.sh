# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before updating the integration test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_approval_integration.py /opt/ai-defense-manager/tests/test_approval_integration.py.pre-principal
