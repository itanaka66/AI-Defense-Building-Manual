# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: regression check of the whole shadow including the new settings tests
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
