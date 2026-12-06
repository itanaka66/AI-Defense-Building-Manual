# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the creation state and end of the new HTTP test file
# Changes: none

stat -c '%A %U:%G %s bytes %n' /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py && tail -n 15 /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py
