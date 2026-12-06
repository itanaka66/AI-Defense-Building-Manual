# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check and check of the change difference
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py && diff -u /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py.pre-request-assertions /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py
