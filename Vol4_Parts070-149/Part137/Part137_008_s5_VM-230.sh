# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run all shadow tests after the principal audit changes
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v'
