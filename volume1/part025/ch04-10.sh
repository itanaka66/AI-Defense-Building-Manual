# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 4: Setting It and Restarting
# Section: 4.4 Restarting
# Run on: security-core VM 220 (root)
# Script 10 of chapter 4 in this part

systemctl show wazuh-indexer -p ActiveState -p SubState -p MainPID -p NRestarts -p ActiveEnterTimestamp
