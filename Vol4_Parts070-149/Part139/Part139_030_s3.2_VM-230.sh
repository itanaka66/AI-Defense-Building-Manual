# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check with all shadow tests
# Changes: none (shadow test DBs only. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
