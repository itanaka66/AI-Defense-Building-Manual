# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 1: Investigating the Existing Monitoring
# Section: 1.4 Node Exporter's Settings
# Run on: VM 220
# Script 6 of chapter 1 in this part

echo "===== EXPORTER DEFAULT CONFIG ====="
cat /etc/default/prometheus-node-exporter

echo "===== PROMETHEUS DIRECTORIES ====="
ls -ld /etc/prometheus /var/lib/prometheus 2>&1

echo "===== EXPORTER USER ====="
id prometheus

echo "===== COLLECTOR STATE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /var/lib/wazuh-collector \
  /var/lib/wazuh-collector/state.json
