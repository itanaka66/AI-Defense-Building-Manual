# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 3: Failing When Run by the Timer
# Section: 3.3 Investigating the Cause
# Run on: VM 220
# Script 7 of chapter 3 in this part

echo "===== WAZUH PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-*.pid' -printf '%f\n' | sort

echo "===== PSTATUS IMPLEMENTATION ====="
sed -n '460,498p' /var/ossec/bin/wazuh-control

echo "===== START SCRIPT LOCK DIRECTORY ====="
ls -ld /var/ossec/var/start-script-lock 2>&1
