# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final re-verification of the whole test suite
# Changes: none

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest -q --tb=short --maxfail=10 tests
