# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 1: Checking What Is Saved
# Section: 1.4 The Continuous Reading Loop
# Run on: security-core VM 220 (root)
# Script 5 of chapter 1 in this part

python3 - <<'PY'
p = "/usr/local/lib/wazuh-collector/collector.py"
ranges = [(249, 296), (458, 503), (579, 680)]
with open(p, encoding="utf-8") as f:
    lines = f.readlines()
for start, end in ranges:
    print(f"\n===== collector.py:{start}-{end} =====")
    for n in range(start, min(end, len(lines)) + 1):
        print(f"{n}: {lines[n-1].rstrip()}")
PY
