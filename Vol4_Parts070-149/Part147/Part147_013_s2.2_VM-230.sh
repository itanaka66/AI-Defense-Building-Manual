# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: run the whole shadow test suite
# Changes: none (test runs only)
cd /var/tmp/ai-defense-manager-shadow && PYTHONPATH=/var/tmp/ai-defense-manager-shadow:/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/pytest -q
