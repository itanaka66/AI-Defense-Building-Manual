# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm all test results for the current shadow implementation
# Changes: none (test runs only)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -p "test_*.py"'
