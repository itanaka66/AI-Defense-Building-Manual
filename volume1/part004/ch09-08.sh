# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 9: Exception Handling for File Operations and Final Checks
# Section: 9.3 Unexpected Exceptions and systemd's Automatic Restart
# Run on: security-core VM 220 (root)
# Script 8 of chapter 9 in this part

systemctl show wazuh-collector.service \
  -p Restart \
  -p RestartUSec \
  -p NRestarts \
  -p ActiveState \
  -p SubState
