# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 11: Creating the Integrated Infrastructure Dashboard
# Section: 11.2 Creating the Dashboard
# Run on: LXC 105 lxc-grafana (root)
# Script 2 of chapter 11 in this part

set -e

python3 - <<'PY'
import json
from pathlib import Path

path = Path("/var/lib/grafana/dashboards/infrastructure-overview.json")

if path.exists():
    raise SystemExit(f"ERROR: {path} already exists. No overwrite performed.")

ds = {"type": "prometheus", "uid": "dfsldbphmj9c0e"}
jobs = '(pve-node|security-core|postgresql-node|prometheus-node|grafana-node)'

def panel(pid, title, ptype, x, y, w, h, exprs, unit, instant=False):
    targets = []
    for i, (expr, legend) in enumerate(exprs):
        targets.append({
            "refId": chr(65+i),
            "expr": expr,
            "legendFormat": legend,
            "instant": instant,
            "range": not instant
        })

    defaults = {
        "unit": unit,
        "color": {"mode": "palette-classic"},
        "custom": {
            "drawStyle": "line",
            "lineInterpolation": "smooth",
            "lineWidth": 2,
            "fillOpacity": 12,
            "showPoints": "never",
            "spanNulls": False
        }
    }

    if title == "Host Availability":
        defaults["color"] = {"mode": "thresholds"}
        defaults["thresholds"] = {
            "mode": "absolute",
            "steps": [
                {"color": "red", "value": None},
                {"color": "green", "value": 1}
            ]
        }
    elif unit == "percent":
        defaults["min"] = 0
        defaults["max"] = 100

    options = (
        {
            "reduceOptions": {
                "values": False,
                "calcs": ["lastNotNull"],
                "fields": ""
            },
            "orientation": "auto",
            "textMode": "auto",
            "colorMode": "background" if title == "Host Availability" else "value",
            "graphMode": "area",
            "justifyMode": "auto",
            "showPercentChange": False,
            "percentChangeColorMode": "standard"
        }
        if ptype == "stat"
        else {
            "legend": {
                "showLegend": True,
                "displayMode": "list",
                "placement": "bottom",
                "calcs": []
            },
            "tooltip": {"mode": "multi", "sort": "desc"}
        }
    )

    return {
        "id": pid,
        "title": title,
        "type": ptype,
        "datasource": ds,
        "gridPos": {"h": h, "w": w, "x": x, "y": y},
        "fieldConfig": {"defaults": defaults, "overrides": []},
        "targets": targets,
        "options": options
    }

panels = [
    panel(1, "Host Availability", "stat", 0, 0, 24, 5, [
        (f'up{{job=~"{jobs}"}}', "{{host}}")
    ], "short", True),

    panel(2, "CPU Usage by Host", "timeseries", 0, 5, 12, 8, [
        (f'100 * (1 - avg by (host) (rate(node_cpu_seconds_total{{job=~"{jobs}",mode="idle"}}[5m])))',
         "{{host}}")
    ], "percent"),

    panel(3, "Memory Usage by Host", "timeseries", 12, 5, 12, 8, [
        (f'100 * (1 - max by (host) (node_memory_MemAvailable_bytes{{job=~"{jobs}"}}) / max by (host) (node_memory_MemTotal_bytes{{job=~"{jobs}"}}))',
         "{{host}}")
    ], "percent"),

    panel(4, "Maximum Filesystem Usage by Host", "timeseries", 0, 13, 12, 8, [
        (f'max by (host) (100 * (1 - node_filesystem_avail_bytes{{job=~"{jobs}",fstype!~"tmpfs|overlay|squashfs"}} / node_filesystem_size_bytes{{job=~"{jobs}",fstype!~"tmpfs|overlay|squashfs"}}))',
         "{{host}}")
    ], "percent"),

    panel(5, "Network Traffic by Host", "timeseries", 12, 13, 12, 8, [
        (f'sum by (host) (rate(node_network_receive_bytes_total{{job=~"{jobs}",device!~"lo"}}[5m]))',
         "{{host}} RX"),
        (f'sum by (host) (rate(node_network_transmit_bytes_total{{job=~"{jobs}",device!~"lo"}}[5m]))',
         "{{host}} TX")
    ], "Bps"),

    panel(6, "Disk I/O by Host", "timeseries", 0, 21, 12, 8, [
        (f'sum by (host) (rate(node_disk_read_bytes_total{{job=~"{jobs}"}}[5m]))',
         "{{host}} Read"),
        (f'sum by (host) (rate(node_disk_written_bytes_total{{job=~"{jobs}"}}[5m]))',
         "{{host}} Write")
    ], "Bps"),

    panel(7, "Host Uptime", "stat", 12, 21, 12, 8, [
        (f'time() - node_boot_time_seconds{{job=~"{jobs}"}}',
         "{{host}}")
    ], "s", True)
]

dashboard = {
    "uid": "infra-unified-overview",
    "title": "Integrated Infrastructure Overview",
    "description": "Unified monitoring for PVE, Security Core, PostgreSQL, Prometheus and Grafana.",
    "tags": ["infrastructure", "node-exporter", "victoriametrics"],
    "timezone": "browser",
    "schemaVersion": 41,
    "version": 1,
    "refresh": "30s",
    "time": {"from": "now-1h", "to": "now"},
    "panels": panels,
    "annotations": {
        "list": [{
            "builtIn": 1,
            "datasource": {"type": "grafana", "uid": "-- Grafana --"},
            "enable": True,
            "hide": True,
            "iconColor": "rgba(0, 211, 255, 1)",
            "name": "Annotations & Alerts",
            "type": "dashboard"
        }]
    }
}

path.write_text(json.dumps(dashboard, indent=2) + "\n")
print("Created:", path)
print("UID:", dashboard["uid"])
print("Panels:", len(panels))
for p in panels:
    print("-", p["title"])
PY

chown grafana:grafana /var/lib/grafana/dashboards/infrastructure-overview.json
chmod 640 /var/lib/grafana/dashboards/infrastructure-overview.json

echo
echo "=== JSON VALIDATION ==="
python3 -m json.tool \
  /var/lib/grafana/dashboards/infrastructure-overview.json \
  >/dev/null && echo "JSON: VALID"

echo
echo "=== FILE PERMISSIONS ==="
ls -l /var/lib/grafana/dashboards/infrastructure-overview.json

echo
echo "=== GRAFANA READ ACCESS ==="
runuser -u grafana -- test -r \
  /var/lib/grafana/dashboards/infrastructure-overview.json \
  && echo "READABLE: YES"
