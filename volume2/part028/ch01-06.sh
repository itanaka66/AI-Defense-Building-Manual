# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 1: Checking What Is Saved
# Section: 1.4 The Continuous Reading Loop
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for n in range(675, min(760, len(lines)) + 1):
    line = lines[n-1]
    if any(x in line.lower() for x in ("password", "passwd", "secret", "token", "dsn", "api_key")):
        print(f"{n}: [SENSITIVE LINE OMITTED]")
    else:
        print(f"{n}: {line.rstrip()}")
PY
