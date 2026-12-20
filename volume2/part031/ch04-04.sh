# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 4: Recording the State Before the Switch
# Section: 4.3 Service and Storage Status
# Run on: VM 220
# Script 4 of chapter 4 in this part

systemctl show wazuh-collector.service -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus
