# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check by all shadow tests
# Changes: none (only a test-only temporary DB is used)

cd /var/tmp/ai-defense-manager-shadow || exit 1

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v
