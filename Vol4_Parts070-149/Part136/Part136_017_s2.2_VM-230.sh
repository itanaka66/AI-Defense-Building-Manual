# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the whole shadow test suite
# Changes: none (only creates and discards temporary test DBs)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
