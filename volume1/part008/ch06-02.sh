# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 6: Creating the PVE Dashboard
# Section: 6.2 Creating the Dashboard and the Provisioning Settings
# Run on: LXC 105 lxc-grafana (root)
# Script 2 of chapter 6 in this part

python3 - <<'PY'
import json
import os
from pathlib import Path

provider = Path("/etc/grafana/provisioning/dashboards/pve.yaml")
directory = Path("/var/lib/grafana/dashboards")
dashboard_file = directory / "pve-overview.json"

if provider.exists() or dashboard_file.exists():
    raise SystemExit("ABORT: a file with the same name exists. Not overwriting.")

directory.mkdir(parents=True, exist_ok=True)

ds = {"type": "prometheus", "uid": "dfsldbphmj9c0e"}

def panel(pid, title, expr, unit, x, y, w=12, h=8, kind="timeseries"):
    return {
        "id": pid,
        "title": title,
        "type": kind,
        "datasource": ds,
        "gridPos": {"x": x, "y": y, "w": w, "h": h},
        "targets": [{
            "refId": "A",
            "expr": expr,
            "legendFormat": "{{instance}} {{device}} {{mountpoint}}",
            "range": True
        }],
        "fieldConfig": {
            "defaults": {"unit": unit},
            "overrides": []
        },
        "options": {
            "legend": {"showLegend": True},
            "tooltip": {"mode": "multi"}
        }
    }

panels = [
    panel(1, "CPU Usage", 
          '100 * (1 - avg by(instance) (rate(node_cpu_seconds_total{job="pve-node",mode="idle"}[5m])))',
          "percent", 0, 0),
    panel(2, "Memory Usage",
          '100 * (1 - node_memory_MemAvailable_bytes{job="pve-node"} / node_memory_MemTotal_bytes{job="pve-node"})',
          "percent", 12, 0),
    panel(3, "Filesystem Usage",
          '100 * (1 - node_filesystem_avail_bytes{job="pve-node",fstype!~"tmpfs|overlay|squashfs"} / node_filesystem_size_bytes{job="pve-node",fstype!~"tmpfs|overlay|squashfs"})',
          "percent", 0, 8),
    panel(4, "Network Traffic",
          'rate(node_network_receive_bytes_total{job="pve-node",device!~"lo"}[5m])',
          "Bps", 12, 8),
    panel(5, "Disk I/O",
          'rate(node_disk_read_bytes_total{job="pve-node"}[5m])',
          "Bps", 0, 16),
    panel(6, "Host Uptime",
          'time() - node_boot_time_seconds{job="pve-node"}',
          "s", 12, 16, kind="stat")
]

dashboard = {
    "id": None,
    "uid": "pve-host-overview",
    "title": "PVE Host Overview",
    "tags": ["proxmox", "pve", "infrastructure"],
    "timezone": "browser",
    "schemaVersion": 41,
    "version": 1,
    "refresh": "30s",
    "time": {"from": "now-6h", "to": "now"},
    "panels": panels
}

provider_text = """apiVersion: 1
providers:
  - name: 'pve'
    orgId: 1
    folder: 'Infrastructure'
    type: file
    disableDeletion: true
    editable: true
    updateIntervalSeconds: 30
    options:
      path: /var/lib/grafana/dashboards
"""

dashboard_file.write_text(
    json.dumps(dashboard, ensure_ascii=False, indent=2) + "\n"
)
provider.write_text(provider_text)

os.chown(directory, 472, 472)
os.chmod(directory, 0o750)
os.chown(dashboard_file, 472, 472)
os.chmod(dashboard_file, 0o640)
os.chown(provider, 0,  gid := __import__("grp").getgrnam("grafana").gr_gid)
os.chmod(provider, 0o640)

# Verify by re-reading the JSON
json.loads(dashboard_file.read_text())

print("SUCCESS: Dashboard JSON created and validated")
print("Dashboard:", dashboard_file)
print("Provider:", provider)
print("Panels:", len(panels))
print("Grafana service was not restarted.")
PY

echo
echo "=== CREATED FILES ==="
ls -l /etc/grafana/provisioning/dashboards/pve.yaml \
      /var/lib/grafana/dashboards/pve-overview.json
