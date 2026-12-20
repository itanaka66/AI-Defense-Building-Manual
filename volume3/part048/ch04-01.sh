# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 4: Rewriting the Two Files
# Section: 4.1 Last Check Before the Change
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== PRE-IMPLEMENTATION SOURCE AND BACKUP AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
from pathlib import Path

app = Path("/opt/ai-defense-manager/app")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

targets = {
    "services/wazuh_relay.py": [
        "_severity",
        "_convert_alert",
        "fetch_wazuh_events",
    ],
    "services/event_sanitizer.py": [
        "sanitize_event_summary",
        "redact_ip",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
    ],
}

for relative, functions in targets.items():
    source_path = app / relative
    backup_path = backup / "app" / relative

    print(f"\n===== {relative} =====")
    print(f"SOURCE_EXISTS={source_path.is_file()}")
    print(f"BACKUP_EXISTS={backup_path.is_file()}")

    if not source_path.is_file() or not backup_path.is_file():
        print("AUDIT=FAILED")
        continue

    source_hash = hashlib.sha256(source_path.read_bytes()).hexdigest()
    backup_hash = hashlib.sha256(backup_path.read_bytes()).hexdigest()

    print(f"BACKUP_HASH_MATCH={source_hash == backup_hash}")
    print(f"SOURCE_SHA256={source_hash}")

    tree = ast.parse(source_path.read_text(encoding="utf-8"))

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in functions:
                print(f"\n--- FUNCTION {node.name} ---")
                print(ast.unparse(node))

    print("\n--- IMPORTS ---")
    for node in tree.body:
        if isinstance(node, (ast.Import, ast.ImportFrom)):
            print(ast.unparse(node))

print("\nSERVICE_STATE=NOT_CHANGED")
print("DATABASE_ACCESSED=NO")
print("NETWORK_REQUESTS=NO")
print("FILES_MODIFIED=NO")
PY
