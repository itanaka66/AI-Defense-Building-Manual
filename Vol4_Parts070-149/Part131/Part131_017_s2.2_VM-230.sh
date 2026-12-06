# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: re-run the existing Wazuh relay conversion tests
# Changes: none (except cache generation by running tests)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_wazuh_relay -v'
