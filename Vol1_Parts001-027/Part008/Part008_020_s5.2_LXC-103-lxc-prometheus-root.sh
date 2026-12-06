echo "=== GLOBAL CONFIG ==="
sed -n '1,12p' /etc/prometheus/prometheus.yml

echo
echo "=== REMOTE WRITE CONFIG ==="
tail -n 12 /etc/prometheus/prometheus.yml

echo
echo "=== FINAL VALIDATION ==="
promtool check config /etc/prometheus/prometheus.yml
