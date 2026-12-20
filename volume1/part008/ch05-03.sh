# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.2 Adding the Forwarding Settings
# Run on: LXC 103 lxc-prometheus (root)
# Script 3 of chapter 5 in this part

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
