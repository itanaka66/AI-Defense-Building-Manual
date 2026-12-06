# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow unit tests
# Purpose: regression check after the analysis history principal change
# No changes: test runs only. Production, existing DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
