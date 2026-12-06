python3 - <<'PY'
from pathlib import Path
import re

path = Path("/etc/prometheus/prometheus.yml")
text = path.read_text()

text = re.sub(
    r'\nexternal_labels:\n  prometheus_source: "lxc-prometheus"\n',
    '\n',
    text,
    count=1
)

pattern = r'(?m)^global:\n'
if not re.search(pattern, text):
    raise SystemExit("ERROR: global section not found")

text = re.sub(
    pattern,
    'global:\n  external_labels:\n    prometheus_source: "lxc-prometheus"\n',
    text,
    count=1
)

path.write_text(text)
print("external_labels moved under global")
PY

echo
echo "=== VALIDATE CONFIG ==="
promtool check config /etc/prometheus/prometheus.yml
