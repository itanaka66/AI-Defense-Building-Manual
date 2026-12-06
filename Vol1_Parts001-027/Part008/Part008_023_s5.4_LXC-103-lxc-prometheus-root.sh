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
