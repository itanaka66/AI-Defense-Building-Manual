# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 3: Modules and Data Flow
# Section: 3.5 Tracing the Data Flow
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== EXISTING EVENT DATAFLOW AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "api/wazuh.py",
    "api/analysis.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "services/event_sanitizer.py",
]

for relative in targets:
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, ast.ImportFrom):
            names = ",".join(alias.name for alias in node.names)
            print(
                f"IMPORT_FROM={node.module or '.'} "
                f"SYMBOLS={names}"
            )

        elif isinstance(node, ast.FunctionDef) or isinstance(node, ast.AsyncFunctionDef):
            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, (ast.Assign, ast.AnnAssign, ast.NamedExpr)):
                    targets_list = []

                    raw_targets = (
                        child.targets if isinstance(child, ast.Assign)
                        else [child.target]
                    )

                    for target in raw_targets:
                        if isinstance(target, ast.Name):
                            targets_list.append(target.id)
                        elif isinstance(target, ast.Attribute):
                            targets_list.append(target.attr)

                    if targets_list:
                        print("  ASSIGN_TARGETS=" + ",".join(targets_list))

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else "dynamic"
                    )
                    keywords = ",".join(
                        keyword.arg or "**kwargs"
                        for keyword in child.keywords
                    )
                    if name in (
                        "SecurityEvent", "AIAnalysisRequest",
                        "analyze_events", "fetch_wazuh_events",
                        "_convert_alert", "sanitize_event_summary",
                        "model_validate", "model_dump", "post",
                        "json", "dumps", "loads"
                    ):
                        print(
                            f"  CALL={name} "
                            f"KEYWORDS={keywords or 'none'}"
                        )

                elif isinstance(child, ast.Attribute):
                    if child.attr in (
                        "event_summary", "source", "severity",
                        "event_category", "rule_id",
                        "rule_description", "agent_id",
                        "agent_name", "source_ip", "destination_ip",
                        "full_log", "data", "timestamp"
                    ):
                        print(f"  FIELD_ACCESS={child.attr}")

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("SQL_AND_CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
