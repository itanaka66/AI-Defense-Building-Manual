# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.4 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 7 of chapter 8 in this part

set -e

BACKUP="/etc/prometheus/prometheus.yml.pre-postgresql-node.$(date +%Y%m%d-%H%M%S)"
cp -a /etc/prometheus/prometheus.yml "$BACKUP"

python3 - <<'PY'
from pathlib import Path

p = Path("/etc/prometheus/prometheus.yml")
s = p.read_text()

marker = '''  - job_name: "security-core"
    static_configs:
      - targets:
          - 192.168.0.220:9100
        labels:
          host: "security-core"
          role: "security"
'''

addition = marker + '''
  - job_name: "postgresql-node"
    static_configs:
      - targets:
          - 192.168.0.151:9100
        labels:
          host: "postgresql"
          role: "database"
'''

if s.count(marker) != 1:
    raise SystemExit("ERROR: security-core block is not unique; no change made")
if 'job_name: "postgresql-node"' in s:
    raise SystemExit("ERROR: postgresql-node already exists; no change made")

p.write_text(s.replace(marker, addition, 1))
print("Added postgresql-node scrape job.")
PY

echo
echo "=== PROMETHEUS CONFIG VALIDATION ==="
promtool check config /etc/prometheus/prometheus.yml

echo
echo "=== BACKUP ==="
echo "$BACKUP"
