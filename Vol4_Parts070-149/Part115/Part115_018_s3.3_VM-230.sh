# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the full shadow test suite
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests \
  -v
