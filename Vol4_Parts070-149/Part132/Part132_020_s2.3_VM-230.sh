# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression tests of the whole shadow
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
