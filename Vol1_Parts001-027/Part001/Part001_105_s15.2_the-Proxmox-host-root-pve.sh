echo "===== MEMORY CONFIG ====="
pct config 105 | grep -E '^(memory|swap|cores):'

echo "===== CONTAINER MEMORY ====="
pct exec 105 -- free -h

echo "===== GRAFANA SERVICE ====="
pct exec 105 -- systemctl is-active grafana-server
