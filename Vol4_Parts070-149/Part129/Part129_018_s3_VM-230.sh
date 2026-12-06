# Run on: ai-defense-manager VM
# Run as: root (tests run as ai-defense)
# Purpose: regression check of the whole shadow test suite
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
