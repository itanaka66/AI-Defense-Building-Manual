# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.1 Checking the Current State and Backing Up
# Run on: LXC 103 lxc-prometheus (root)
# Script 2 of chapter 5 in this part

echo "=== CONFIG BACKUP ==="
cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.pre-remote-write.$(date +%Y%m%d-%H%M%S)

echo "=== CONFIG TAIL ==="
tail -n 35 /etc/prometheus/prometheus.yml
