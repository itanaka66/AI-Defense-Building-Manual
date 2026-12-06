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
