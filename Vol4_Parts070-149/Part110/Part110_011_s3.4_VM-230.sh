# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check of the whole shadow test suite
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
