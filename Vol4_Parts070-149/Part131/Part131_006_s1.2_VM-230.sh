# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference and syntax of the relay service change
# Changes: none (except cache generation by py_compile)

diff -u /opt/ai-defense-manager/app/services/wazuh_relay.py /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
