# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: integrated re-verification of the whole shadow test suite
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
