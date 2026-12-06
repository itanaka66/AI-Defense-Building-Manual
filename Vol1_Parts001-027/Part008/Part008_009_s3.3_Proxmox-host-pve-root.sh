cp -a /etc/default/prometheus-node-exporter \
  /etc/default/prometheus-node-exporter.bak

sed -i \
  's/^ARGS=.*/ARGS="--web.listen-address=192.168.0.240:9100"/' \
  /etc/default/prometheus-node-exporter

echo "=== UPDATED CONFIG ==="
cat /etc/default/prometheus-node-exporter
