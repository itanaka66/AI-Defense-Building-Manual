# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.2 Production Health and Preserving the Test Version
# Run on: security-core VM 220 (root)
# Script 4 of chapter 8 in this part

systemctl is-active wazuh-collector &&
systemctl show wazuh-collector \
  -p MainPID -p NRestarts -p ActiveEnterTimestamp &&
sha256sum /usr/local/lib/wazuh-collector/collector.py &&
stat -c '%U:%G %a %s %y' \
  /var/lib/wazuh-collector/state.json
