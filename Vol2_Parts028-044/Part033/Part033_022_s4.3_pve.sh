pct exec 103 -- bash -lc '
echo "===== RULE FILE CONFIGURATION ====="
grep -n -A 8 -B 3 "rule_files:" /etc/prometheus/prometheus.yml
echo "===== EXISTING RULE FILES ====="
find /etc/prometheus -maxdepth 3 -type f \
  \( -name "*.yml" -o -name "*.yaml" \) -printf "%p\n"
echo "===== ALERTMANAGER SERVICE ====="
systemctl is-active prometheus-alertmanager 2>/dev/null || true
echo "===== ALERTMANAGER TARGET CONFIG ====="
grep -n -A 8 -B 3 "alertmanagers:" /etc/prometheus/prometheus.yml
'
