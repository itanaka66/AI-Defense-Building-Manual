# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 69 — Chapter 3: Having Wazuh Manager Load the Rules
# Section: 3.1 What a Reload Does
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== VM220: WAZUH RELOAD IMPLEMENTATION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '640,675p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload function definitions ---"
grep -n -E 'reload_service|restart_service|is_systemd' \
  /var/ossec/bin/wazuh-control | head -60

echo
echo "--- 3. Script permissions ---"
stat -c '%A %U:%G %n' /var/ossec/bin/wazuh-control

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
