# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the Wazuh relay HTTP test before changing it
# Changes: creates 1 backup file in the shadow. No change to production

cp -p /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py.pre-request-assertions
