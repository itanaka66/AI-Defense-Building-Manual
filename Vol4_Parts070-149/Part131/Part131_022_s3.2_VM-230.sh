# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check with unit tests of the whole shadow
# Changes: none (except cache generation by running tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
