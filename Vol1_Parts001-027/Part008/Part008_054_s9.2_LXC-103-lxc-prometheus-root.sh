set -e

BACKUP="/etc/prometheus/prometheus.yml.pre-prometheus-node.$(date +%Y%m%d-%H%M%S)"
cp -a /etc/prometheus/prometheus.yml "$BACKUP"

python3 - <<'PY'
from pathlib import Path

p = Path("/etc/prometheus/prometheus.yml")
s = p.read_text()

marker = '''  - job_name: "postgresql-node"
    static_configs:
      - targets:
          - 192.168.0.151:9100
        labels:
          host: "postgresql"
          role: "database"
'''

addition = marker + '''
  - job_name: "prometheus-node"
    static_configs:
      - targets:
          - 192.168.0.197:9100
        labels:
          host: "prometheus"
          role: "monitoring"
'''

if s.count(marker) != 1:
    raise SystemExit("ERROR: postgresql-node block is not unique; no change made")
if 'job_name: "prometheus-node"' in s:
    raise SystemExit("ERROR: prometheus-node already exists; no change made")

p.write_text(s.replace(marker, addition, 1))
print("Added prometheus-node scrape job.")
PY

echo
echo "=== CONFIG VALIDATION ==="
promtool check config /etc/prometheus/prometheus.yml

echo
echo "=== BACKUP ==="
echo "$BACKUP"
