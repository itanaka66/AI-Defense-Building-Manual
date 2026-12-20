# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 3: Repairing the Configuration File
# Section: 3.3 Testing the Logcollector Configuration
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== WAZUH LOGCOLLECTOR CONFIG TEST ====="
/var/ossec/bin/wazuh-logcollector -t
RESULT=$?

echo
echo "LOGCOLLECTOR_TEST_EXIT_CODE=$RESULT"

echo
echo "===== WAZUH MANAGER STATE ====="
systemctl is-active wazuh-manager

echo
echo "===== WAZUH LOGCOLLECTOR PROCESS ====="
pgrep -a wazuh-logcollector
