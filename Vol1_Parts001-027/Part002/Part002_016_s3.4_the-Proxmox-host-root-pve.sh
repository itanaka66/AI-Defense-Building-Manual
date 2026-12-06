pct exec 109 -- python3 - <<'PY'
import importlib.util
from collections import Counter

path = "/usr/local/sbin/postgresql-wazuh-filter.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

counts = Counter()
unmatched = Counter()

with open(module.SOURCE, encoding="utf-8", errors="replace") as f:
    for line in f:
        event = module.classify(line)
        if event:
            name = event.strip().split()[-1]
            counts[name] += 1
        else:
            for level in ("PANIC", "FATAL", "ERROR", "WARNING"):
                if f" {level}:" in line:
                    unmatched[level] += 1

print("===== FILTER MATCH COUNTS =====")
for name, count in sorted(counts.items()):
    print(f"{name}: {count}")

print("===== UNMATCHED SEVERITY COUNTS =====")
for name, count in sorted(unmatched.items()):
    print(f"{name}: {count}")

print("===== RESULT =====")
print("PASS" if not unmatched else "REVIEW REQUIRED")
PY
