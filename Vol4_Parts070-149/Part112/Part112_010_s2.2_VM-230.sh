# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rerun the 7 shadow execution API integration tests
# Changes: none (only a test-only temporary DB is used)

cd /var/tmp/ai-defense-manager-shadow || exit 1

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest tests.test_execution_api -v
