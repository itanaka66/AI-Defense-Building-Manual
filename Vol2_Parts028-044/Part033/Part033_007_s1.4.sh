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
