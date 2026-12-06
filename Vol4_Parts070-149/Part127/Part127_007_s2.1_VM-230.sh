# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: regression check of the whole shadow including the added tests
# Changes: none (only a temporary test DB created)

cd /var/tmp/ai-defense-manager-shadow || exit 1
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
