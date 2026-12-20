# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 1: Investigating the Existing Monitoring
# Section: 1.4 Node Exporter's Settings
# Run on: VM 220
# Script 5 of chapter 1 in this part

echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter.service

echo "===== NODE EXPORTER COMMAND LINE ====="
tr '\0' ' ' < /proc/806/cmdline
echo

echo "===== TEXTFILE COLLECTOR DIRECTORIES ====="
find /etc/prometheus /var/lib/prometheus \
  -maxdepth 3 -type d -iname '*textfile*' -print 2>/dev/null
