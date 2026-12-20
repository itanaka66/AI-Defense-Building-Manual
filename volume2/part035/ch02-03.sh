# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 2: Testing the Rules
# Section: 2.2 Adding the Expected Annotations
# Run on: pve
# Script 3 of chapter 2 in this part

pct exec 103 -- bash -lc '
python3 - <<'"'"'PY'"'"'
from pathlib import Path

p = Path("/tmp/wazuh-platform-alerts.test.yml")
lines = p.read_text().splitlines()

annotations = {
    "WazuhManagerDown": (
        "Wazuh Manager is not running",
        "Wazuh Manager has been unavailable for at least 1 minute."
    ),
    "WazuhManagerDaemonDown": (
        "A required Wazuh Manager daemon is down",
        "A required Wazuh Manager daemon has been down for at least 1 minute. Check the daemon label."
    ),
    "WazuhIndexerDown": (
        "Wazuh Indexer is unreachable",
        "Wazuh Indexer health endpoint has failed for at least 1 minute."
    ),
    "WazuhDashboardDown": (
        "Wazuh Dashboard is unreachable",
        "Wazuh Dashboard endpoint has failed for at least 1 minute."
    ),
    "WazuhAPIDown": (
        "Wazuh API is unreachable",
        "Wazuh API endpoint has failed for at least 1 minute."
    ),
    "WazuhPlatformMetricsMissing": (
        "Wazuh Platform metrics are missing",
        "One or more Wazuh Platform health metrics have been absent from Prometheus for at least 1 minute."
    ),
    "WazuhPlatformMetricsStale": (
        "Wazuh Platform metrics file is stale",
        "The Wazuh Platform metrics textfile has not been updated for more than 60 seconds."
    ),
}

out = []
current = None
added = set()

for line in lines:
    out.append(line)
    stripped = line.strip()

    if stripped.startswith("alertname: "):
        current = stripped.split(": ", 1)[1]

    if current in annotations and stripped.startswith("component: "):
        summary, description = annotations[current]
        out.extend([
            "            exp_annotations:",
            "              summary: " + summary,
            "              description: " + description
        ])
        added.add(current)
        current = None

missing = set(annotations) - added
if missing:
    raise RuntimeError("Could not update: " + ", ".join(sorted(missing)))

p.write_text("\n".join(out) + "\n")
print("ANNOTATIONS_ADDED:", len(added))
PY

echo "===== ANNOTATION COUNT ====="
grep -c "exp_annotations:" /tmp/wazuh-platform-alerts.test.yml
echo "===== UPDATED EXPECTATIONS ====="
grep -n -A8 "alertname: WazuhManagerDown" /tmp/wazuh-platform-alerts.test.yml
'
