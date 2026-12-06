echo "===== WAZUH API CONFIGURATION TEST ====="
sudo /var/ossec/bin/wazuh-apid -t
RC=$?
echo "API_CONFIG_TEST_EXIT=$RC"
echo "===== TEST COMPLETE ====="
