echo "===== NODE EXPORTER ====="
systemctl status prometheus-node-exporter.service --no-pager -l

echo "===== AI DEFENSE RELAY ====="
systemctl status ai-defense-relay.service --no-pager -l

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(9100|9200|5601|8000|9090|9187)\b' || true
