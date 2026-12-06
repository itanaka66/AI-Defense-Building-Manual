echo "===== AVAILABLE MONITORING TOOLS ====="
for cmd in curl python3 systemctl ss; do
  command -v "$cmd"
done

echo "===== NODE EXPORTER SERVICE ====="
systemctl show prometheus-node-exporter \
  -p ActiveState -p SubState -p MainPID

echo "===== NODE EXPORTER TEXTFILE DIRECTORY ====="
ls -ld /var/lib/prometheus/node-exporter

echo "===== EXISTING TEXTFILE METRICS ====="
find /var/lib/prometheus/node-exporter \
  -maxdepth 1 -type f -name '*.prom' \
  -printf '%f\n' | sort
