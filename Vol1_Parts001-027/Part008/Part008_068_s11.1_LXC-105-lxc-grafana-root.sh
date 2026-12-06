echo "=== DASHBOARD PROVISIONING ==="
cat /etc/grafana/provisioning/dashboards/pve.yaml

echo
echo "=== EXISTING DASHBOARD FILES ==="
find /var/lib/grafana/dashboards -maxdepth 1 -type f \
  -printf '%f (%s bytes)\n'

echo
echo "=== EXISTING PVE DASHBOARD SUMMARY ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/grafana/dashboards/pve-overview.json")
d = json.loads(p.read_text())

print("title:", d.get("title"))
print("uid:", d.get("uid"))
print("schemaVersion:", d.get("schemaVersion"))
print("panels:", len(d.get("panels", [])))
for panel in d.get("panels", []):
    print("-", panel.get("title"), "| type:", panel.get("type"))
PY
