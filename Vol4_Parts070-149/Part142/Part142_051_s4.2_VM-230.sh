# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the principal-aware approval API tests
# Changes: none (uses a temporary test DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages:/var/tmp /var/tmp/aidm-test-venv/bin/python -m pytest -q /var/tmp/test_action_approval_principal.py -k TestApprovalHTTP
