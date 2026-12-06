echo "=== CURRENT NODE EXPORTER CONFIG ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== SET LISTEN ADDRESS ==="
cat > /etc/default/prometheus-node-exporter <<'EOF'
ARGS="--web.listen-address=192.168.0.220:9100"
EOF

echo
echo "=== VERIFY CONFIG ==="
cat /etc/default/prometheus-node-exporter
