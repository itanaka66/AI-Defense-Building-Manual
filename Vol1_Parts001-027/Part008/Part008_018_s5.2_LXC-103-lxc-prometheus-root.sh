python3 - <<'PY'
from pathlib import Path

path = Path("/etc/prometheus/prometheus.yml")
text = path.read_text()

if "\nremote_write:" in text or text.startswith("remote_write:"):
    raise SystemExit("ERROR: remote_write already exists; no change made")

addition = '''
external_labels:
  prometheus_source: "lxc-prometheus"

remote_write:
  - url: "http://192.168.0.171:8428/api/v1/write"
'''

path.write_text(text.rstrip() + "\n\n" + addition)
print("remote_write configuration added")
PY

echo
echo "=== VALIDATE CONFIG ==="
promtool check config /etc/prometheus/prometheus.yml
