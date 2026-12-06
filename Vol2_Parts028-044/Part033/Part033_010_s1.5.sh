echo "===== PROMETHEUS READ ACCESS ====="
runuser -u prometheus -- test -r /var/lib/prometheus/node-exporter/apt.prom
echo "EXISTING_METRIC_READ_EXIT=$?"

echo "===== PROMETHEUS DIRECTORY ACCESS ====="
runuser -u prometheus -- test -x /var/lib/prometheus/node-exporter
echo "DIRECTORY_TRAVERSE_EXIT=$?"

echo "===== METRIC DIRECTORY WRITE ACCESS ====="
runuser -u prometheus -- test -w /var/lib/prometheus/node-exporter
echo "DIRECTORY_WRITE_EXIT=$?"
