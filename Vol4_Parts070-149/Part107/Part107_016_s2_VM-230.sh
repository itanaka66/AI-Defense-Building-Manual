# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: regression check of all modules
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -v
