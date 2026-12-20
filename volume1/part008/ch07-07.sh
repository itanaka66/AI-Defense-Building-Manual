# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.4 Adding the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 7 of chapter 7 in this part

set -e

CONFIG=/etc/prometheus/prometheus.yml
BACKUP="${CONFIG}.pre-security-core.$(date +%Y%m%d-%H%M%S)"

cp -a "$CONFIG" "$BACKUP"
echo "BACKUP: $BACKUP"

python3 - <<'PY'
from pathlib import Path

path = Path("/etc/prometheus/prometheus.yml")
text = path.read_text()

if 'job_name: "security-core"' in text:
    raise SystemExit("ABORT: security-core job already exists")

anchor = '''  - job_name: "pve-node"
    static_configs:
      - targets:
          - 192.168.0.240:9100
        labels:
          host: "pve"
          role: "hypervisor"
'''

if text.count(anchor) != 1:
    raise SystemExit("ABORT: expected pve-node block not found exactly once")

addition = anchor + '''
  - job_name: "security-core"
    static_configs:
      - targets:
          - 192.168.0.220:9100
        labels:
          host: "security-core"
          role: "security"
'''

path.write_text(text.replace(anchor, addition, 1))
print("SUCCESS: security-core job added")
PY

echo
echo "=== VALIDATE PROMETHEUS CONFIG ==="
/usr/local/bin/promtool check config "$CONFIG"
