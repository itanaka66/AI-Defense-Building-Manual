# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 6: Checks Before Waiting for the Switch
# Section: 6.2 Wazuh's Version and Settings
# Run on: VM 220
# Script 4 of chapter 6 in this part

echo "===== WAZUH VERSION ====="
 /var/ossec/bin/wazuh-analysisd -V 2>&1 | head -20
echo "===== PROCESS DETAILS ====="
ps -p 1701 -o pid,ppid,user,group,lstart,args
echo "===== EXECUTABLE ====="
readlink -f /proc/1701/exe
