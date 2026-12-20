# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 3: Confirming in PostgreSQL
# Run on: VM 220
# Script 6 of chapter 3 in this part

systemctl show wazuh-collector.service -p ActiveState -p SubState -p MainPID -p NRestarts
