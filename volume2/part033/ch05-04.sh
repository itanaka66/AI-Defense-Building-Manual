# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 5: Alert Rules
# Section: 5.4 Registering in the Prometheus Configuration
# Run on: pve
# Script 4 of chapter 5 in this part

pct exec 103 -- bash -lc '
cp -a /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.pre-wazuh-rules-20261122

python3 - <<'"'"'PY'"'"'
from pathlib import Path

path = Path("/etc/prometheus/prometheus.yml")
content = path.read_text()

old = """rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"
"""
new = """rule_files:
  - "/etc/prometheus/rules/*.yml"
"""

if content.count(old) != 1:
    print("CONFIG_EDIT_ABORTED: expected rule_files block not found exactly once")
else:
    path.write_text(content.replace(old, new, 1))
    print("CONFIG_EDIT: SUCCESS")
PY

echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_CHECK_EXIT=$?"
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
echo "===== RULE FILE REGISTRATION ====="
grep -n -A 3 "^rule_files:" /etc/prometheus/prometheus.yml
'
