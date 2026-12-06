# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: run the whole test suite against the production code
# Changes: none (test runs only)
cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q
