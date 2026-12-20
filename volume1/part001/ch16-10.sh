# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 16: Installing on LXC 109 (postgresql)
# Section: 16.10 Checking the Initial Scans
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 16 in this part

pct exec 109 -- bash -c '
echo "===== WAZUH AGENT INITIAL SCANS ====="
grep -Ei "syscheck|rootcheck|sca|syscollector|evaluation|scan.*(start|end)|scan.*finished" \
  /var/ossec/logs/ossec.log | tail -n 50

echo "===== WARNINGS / ERRORS ====="
grep -Ei "ERROR|WARNING|CRITICAL" \
  /var/ossec/logs/ossec.log | tail -n 20

echo "===== POSTGRESQL SERVICE ====="
systemctl is-active postgresql
'
