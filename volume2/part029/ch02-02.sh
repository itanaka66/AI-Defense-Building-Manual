# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 2: Rewriting the Read Position
# Section: 2.1 Stopping It
# Run on: VM 220
# Script 2 of chapter 2 in this part

systemctl is-active wazuh-collector.service
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState
