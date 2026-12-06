# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all tests of the shadow environment
# Changes: none (test runs only, using a test DB)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
