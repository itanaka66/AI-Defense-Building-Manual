# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the syntax of the fixed Wazuh relay service
# Changes: generates py_compile cache in the shadow

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py
