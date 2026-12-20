# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.6 The Audit Output Method
# Run on: security-core VM 220 (root)
# Script 16 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

for p in Path("/proc").glob("[0-9]*/cmdline"):
    try:
        raw = p.read_bytes().replace(b"\0", b" ").decode(errors="replace")
    except (PermissionError, FileNotFoundError, ProcessLookupError):
        continue

    if "org.opensearch.bootstrap.OpenSearch" in raw:
        print("PID:", p.parent.name)
        for arg in raw.split():
            if "audit" in arg.lower():
                print("AUDIT_ARGUMENT:", arg)
        print("PROCESS_FOUND")
        break
else:
    print("OPENSEARCH_PROCESS_NOT_FOUND")
PY
