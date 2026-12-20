# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 2: A Script That Writes Out the Numbers
# Section: 2.3 Running It Once
# Run on: VM 220
# Script 2 of chapter 2 in this part

python3 /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_EXIT=$?"
echo "===== METRICS FILE ====="
stat -c '%A %U:%G size=%s %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
cat /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/wazuh_collector.prom
echo "PROMETHEUS_READ_EXIT=$?"
