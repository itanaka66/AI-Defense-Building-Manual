# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 4: Adding a Scrape Job to Prometheus
# Section: 4.1 Adding the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 1 of chapter 4 in this part

cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.bak.$(date +%Y%m%d-%H%M%S)

cat >> /etc/prometheus/prometheus.yml <<'EOF'

  - job_name: "pve-node"
    static_configs:
      - targets:
          - 192.168.0.240:9100
        labels:
          host: "pve"
          role: "hypervisor"
EOF

echo "=== VALIDATE CONFIG ==="
promtool check config /etc/prometheus/prometheus.yml
