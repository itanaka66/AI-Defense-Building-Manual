# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the principal-aware test alone
# Changes: temporary DB only. The production DB and app are not changed

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q /var/tmp/test_api_tokens_principal.py
