python3 - <<'PY'
from pathlib import Path

p = Path("/var/log/wazuh-indexer/wazuh-cluster_server.json")
terms = ("audit", "compliance", "ai-defense-reader", "ai_defense_alerts_read")

counts = {term: 0 for term in terms}

with p.open(errors="replace") as f:
    for line in f:
        lower = line.lower()
        for term in terms:
            if term in lower:
                counts[term] += 1

print("FILE:", p.name)
for term, count in counts.items():
    print(f"{term}: {count}")
PY
