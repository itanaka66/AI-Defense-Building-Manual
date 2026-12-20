# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 6: Checks Before Waiting for the Switch
# Section: 6.1 Wazuh's Records and Processes
# Run on: VM 220
# Script 1 of chapter 6 in this part

grep -E 'wazuh-monitord:|wazuh-analysisd:' /var/ossec/logs/ossec.log | grep -Ei 'rotation|rotate|compress|archive|new log|error|warn' | tail -40
