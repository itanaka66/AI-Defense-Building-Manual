# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 1: The VM 230 Side
# Section: 1.1 Are There Wazuh Services?
# Run on: VM 230
# Script 1 of chapter 1 in this part

systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|filebeat|ossec'
