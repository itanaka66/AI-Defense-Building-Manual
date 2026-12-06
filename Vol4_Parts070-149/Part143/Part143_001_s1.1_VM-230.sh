# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the placed Recovery principal test
# Changes: none (uses a test-only temporary DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short tests/test_recovery_api_principal.py
