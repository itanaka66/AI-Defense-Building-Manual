# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 4: Checking Permissions and Restarting
# Section: 4.2 Restoring the Group
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== VM230: RESTORE WAZUH RELAY SOURCE READ PERMISSION ====="

cd /opt/ai-defense-manager

chgrp ai-defense app/services/wazuh_relay.py

echo
echo "--- Updated source metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a' app/services/wazuh_relay.py

echo
echo "--- Service user read test ---"
if runuser -u ai-defense -- test -r app/services/wazuh_relay.py; then
    echo "SERVICE_USER_SOURCE_READABLE=PASS"
else
    echo "SERVICE_USER_SOURCE_READABLE=FAIL"
fi

echo
echo "--- Source integrity ---"
sha256sum app/services/wazuh_relay.py

echo
echo "SOURCE_CONTENT_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
