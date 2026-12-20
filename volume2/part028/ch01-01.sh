# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 1: Checking What Is Saved
# Section: 1.1 The Functions
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import re
p = "/usr/local/lib/wazuh-collector/collector.py"
patterns = re.compile(
    r'^\s*(async\s+)?def\s+|^\s*class\s+|INSERT_SQL|'
    r'extract_event|process_line|full_log|audit_request_body|'
    r'field_names|UniqueViolation|SAVEPOINT|ROLLBACK TO'
)
with open(p, encoding="utf-8") as f:
    for n, line in enumerate(f, 1):
        if patterns.search(line):
            if re.search(r'password|passwd|secret|token|dsn|api_key', line, re.I):
                print(f"{n}: [SENSITIVE LINE OMITTED]")
            else:
                print(f"{n}: {line.rstrip()[:180]}")
PY
