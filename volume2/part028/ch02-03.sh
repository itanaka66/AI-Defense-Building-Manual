# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.1 The Service State
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

systemctl show wazuh-collector.service \
  -p User -p Group -p DynamicUser -p MainPID \
  -p ExecMainCode -p ExecMainStatus \
  -p NRestarts -p Result
