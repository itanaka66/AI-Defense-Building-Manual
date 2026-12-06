# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check collecting and importing the production tests
# Changes: none

cd /opt/ai-defense-manager && PYTHONPATH=/opt/ai-defense-manager/venv/lib/python3.12/site-packages /var/tmp/aidm-test-venv/bin/python -m pytest --collect-only -q tests
