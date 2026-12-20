# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 3: Finding and Deleting the Leftover PID Files
# Section: 3.2 How Startup Is Judged
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== WAZUH PSTATUS IMPLEMENTATION ====="
sed -n '455,510p' /var/ossec/bin/wazuh-control
