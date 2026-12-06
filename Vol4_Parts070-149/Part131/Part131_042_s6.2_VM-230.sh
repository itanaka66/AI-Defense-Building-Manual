# Run on: ai-defense-manager VM
# Run as: root (tests run as the ai-defense user)
# Purpose: run the 2 HTTPS settings tests with bytecode generation disabled
# Changes: none

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_config -v'
