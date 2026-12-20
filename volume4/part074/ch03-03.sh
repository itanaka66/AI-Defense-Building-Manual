# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 3: Finding and Deleting the Leftover PID Files
# Section: 3.2 How Startup Is Judged
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== WAZUH CHECKPID IMPLEMENTATION ====="
grep -n -A55 -B8 'checkpid()' /var/ossec/bin/wazuh-control

echo
echo "===== WAZUH DAEMON LIST DEFINITIONS ====="
grep -n -E '^(DAEMONS|SDAEMONS|CDAEMONS|OP_SDAEMONS|MAX_ITERATION)=' \
  /var/ossec/bin/wazuh-control
