# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 5: Checking the LLM Output
# Section: 5.2 API Return Values and Approval
# Run on: VM 230
# Script 2 of chapter 5 in this part

echo "===== VM230: API RESPONSE AND APPROVAL FLOW AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("app")

for path in sorted((root / "routers").glob("*.py")):
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {path} ---")

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            segment = ast.get_source_segment(source, node) or ""
            if any(term in segment.lower() for term in (
                "analyze_events",
                "save_analysis",
                "proposal",
                "approval",
                "analysis_history",
                "summary",
                "reasoning",
            )):
                print(f"\n### {node.name} (line {node.lineno})")
                print(segment)

print("\n--- ROUTE AND APPROVAL REFERENCES ---")

for path in sorted(root.rglob("*.py")):
    if "__pycache__" in str(path):
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        lower = line.lower()
        if any(term in lower for term in (
            "include_router",
            "approval",
            "action_proposals",
            "analysis_runs",
            "get_analysis",
            "list_analysis",
        )):
            print(f"{path}:{number}: {line.strip()[:220]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
