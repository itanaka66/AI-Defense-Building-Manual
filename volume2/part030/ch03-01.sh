# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 3: Applying the Fix
# Section: 3.1 Restarting
# Run on: VM 220
# Script 1 of chapter 3 in this part

systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
