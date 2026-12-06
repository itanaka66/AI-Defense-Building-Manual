echo "=== CONFIG BACKUP ==="
cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.pre-remote-write.$(date +%Y%m%d-%H%M%S)

echo "=== CONFIG TAIL ==="
tail -n 35 /etc/prometheus/prometheus.yml
