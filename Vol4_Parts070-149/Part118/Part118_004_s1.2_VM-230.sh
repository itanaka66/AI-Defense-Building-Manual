# Run on: ai-defense-manager VM
# Run as: root
# Purpose: final regression check of all tests
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
