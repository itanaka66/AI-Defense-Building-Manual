# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.3 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 5 of chapter 10 in this part

set -e

CONFIG=/etc/prometheus/prometheus.yml
BACKUP="${CONFIG}.pre-grafana-node.$(date +%Y%m%d-%H%M%S)"

cp -a "$CONFIG" "$BACKUP"
echo "Backup: $BACKUP"

python3 - <<'PY'
from pathlib import Path

p = Path("/etc/prometheus/prometheus.yml")
s = p.read_text()

marker = '\n\n\nremote_write:\n'
job = '''
  - job_name: "grafana-node"
    static_configs:
      - targets:
          - 192.168.0.199:9100
        labels:
          host: "grafana"
          role: "visualization"
'''

if 'job_name: "grafana-node"' in s:
    raise SystemExit("ERROR: grafana-node already exists; no changes made.")

if s.count(marker) != 1:
    raise SystemExit("ERROR: expected insertion point not found uniquely; no changes made.")

p.write_text(s.replace(marker, '\n' + job + marker, 1))
print("grafana-node job added.")
PY

echo
echo "=== UPDATED JOB CONFIGURATION ==="
grep -nA9 'job_name: "grafana-node"' "$CONFIG"
