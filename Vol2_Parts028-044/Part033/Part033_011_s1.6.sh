echo "===== COLLECTOR UNIT ====="
systemctl cat wazuh-collector.service

echo "===== STATE JSON STRUCTURE ====="
python3 -c '
import json
p="/var/lib/wazuh-collector/state.json"
with open(p) as f:
    d=json.load(f)
print("keys:", sorted(d.keys()))
print("inode_type:", type(d.get("inode")).__name__)
print("offset_type:", type(d.get("offset")).__name__)
print("inode_positive:", isinstance(d.get("inode"), int) and d["inode"] > 0)
print("offset_nonnegative:", isinstance(d.get("offset"), int) and d["offset"] >= 0)
'
