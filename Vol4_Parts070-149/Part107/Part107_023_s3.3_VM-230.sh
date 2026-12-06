# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: confirm overall regression from the principal judgment change
# Test runs only: no source, DB or production service changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
