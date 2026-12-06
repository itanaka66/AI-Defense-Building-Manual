# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the whole production test suite
# Changes: none (uses a test-only temporary DB)

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short --maxfail=10 tests
