# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: regression check after the recovery principal change
# Read-only: test runs only. No source, DB or production service changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
