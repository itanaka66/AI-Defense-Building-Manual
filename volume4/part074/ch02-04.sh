# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 2: Investigating the Wazuh API Start Failure
# Section: 2.3 The API Settings and Dependency Packages
# Run on: VM 220
# Script 4 of chapter 2 in this part

echo "===== WAZUH API CONFIGURATION TEST ====="
sudo /var/ossec/bin/wazuh-apid -t
RC=$?
echo "API_CONFIG_TEST_EXIT=$RC"
echo "===== TEST COMPLETE ====="
