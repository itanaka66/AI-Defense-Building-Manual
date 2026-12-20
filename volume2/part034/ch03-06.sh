# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 3: Failing When Run by the Timer
# Section: 3.3 Investigating the Cause
# Run on: VM 220
# Script 6 of chapter 3 in this part

echo "===== LOCK IMPLEMENTATION ====="
sed -n '35,110p' /var/ossec/bin/wazuh-control

echo "===== STATUS FUNCTION ====="
sed -n '180,235p' /var/ossec/bin/wazuh-control

echo "===== LOCK FILE STATE ====="
ls -la /var/ossec/var/run/wazuh-control* \
  /var/ossec/var/run/*.lock 2>/dev/null
