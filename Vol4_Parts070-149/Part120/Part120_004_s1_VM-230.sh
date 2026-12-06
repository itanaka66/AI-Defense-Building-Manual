# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the whole shadow including the added tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
