# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 4: Rewriting the Two Files
# Section: 4.2 Reading the Function Definitions
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== AI ANALYSIS FUNCTION SIGNATURES ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = [
    Path("app/services/ai_analysis.py"),
    Path("app/services/wazuh_relay.py"),
]

for path in targets:
    print(f"\n--- {path} ---")
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "analyze_events",
                "_convert_alert",
                "_build_event_payload",
            }:
                print(
                    f"FUNCTION={node.name} "
                    f"LINE={node.lineno} "
                    f"ASYNC={isinstance(node, ast.AsyncFunctionDef)}"
                )
                print(ast.get_source_segment(source, node).splitlines()[0])

    lines = source.splitlines()
    if path.name == "ai_analysis.py":
        print("\n--- AI payload construction context ---")
        for i, line in enumerate(lines, 1):
            if (
                "'events':" in line
                or '"events":' in line
                or "sanitize_event_summary" in line
                or "messages" in line
            ):
                start = max(1, i - 3)
                end = min(len(lines), i + 3)
                print(f"[lines {start}-{end}]")
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
    else:
        print("\n--- Wazuh conversion function context ---")
        for i, line in enumerate(lines, 1):
            if line.startswith("def _convert_alert"):
                start = i
                end = min(len(lines), i + 65)
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
                break
PY

echo
echo "===== FILE HASHES (VERIFY NO CHANGES) ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
