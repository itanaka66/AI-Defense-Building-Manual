echo "===== TEXTFILE DIRECTORY PERMISSIONS ====="
namei -l /var/lib/prometheus/node-exporter

echo "===== EXISTING METRIC FILES ====="
ls -l /var/lib/prometheus/node-exporter/

echo "===== NODE EXPORTER TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^(node_textfile_|node_scrape_collector_success)' \
  | head -40

echo "===== COLLECTOR STATE FILE METADATA ====="
stat -c 'mtime=%y size=%s mode=%a owner=%U:%G' \
  /var/lib/wazuh-collector/state.json
