# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 2: A Script That Writes Out the Wazuh Platform's Numbers
# Section: 2.2 Running It Once
# Run on: VM 220
# Script 3 of chapter 2 in this part

echo "===== RUN PLATFORM METRICS ====="
/usr/bin/python3 /usr/local/sbin/wazuh-platform-metrics.py
echo "SCRIPT_EXIT=$?"

echo "===== GENERATED METRICS ====="
cat /var/lib/prometheus/node-exporter/wazuh_platform.prom

echo "===== FILE PERMISSIONS ====="
stat -c '%A %U:%G %s bytes %n' \
  /var/lib/prometheus/node-exporter/wazuh_platform.prom
