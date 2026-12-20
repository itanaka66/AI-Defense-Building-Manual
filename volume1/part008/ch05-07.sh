# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.4 Checking the Stored Data
# Run on: LXC 103 lxc-prometheus (root)
# Script 7 of chapter 5 in this part

echo "=== PVE FILESYSTEM METRICS ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_filesystem_size_bytes{job="pve-node"})' \
  | python3 -m json.tool

echo
echo "=== PVE NETWORK METRICS ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_network_receive_bytes_total{job="pve-node"})' \
  | python3 -m json.tool

echo
echo "=== PVE DISK I/O METRICS ==="
curl -fsSG 'http://192.168.0.171:8428/api/v1/query' \
  --data-urlencode 'query=count(node_disk_read_bytes_total{job="pve-node"})' \
  | python3 -m json.tool
