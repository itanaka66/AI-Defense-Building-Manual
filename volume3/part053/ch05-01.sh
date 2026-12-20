# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 5: Checking the LLM Output
# Section: 5.1 Processing Just Before Storage
# Run on: VM 230
# Script 1 of chapter 5 in this part

echo "===== VM230: LLM OUTPUT TRUST-BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = {
    "app/services/ai_analysis.py": {
        "analyze_events",
        "_build_event_payload",
    },
    "app/services/analysis_history.py": {
        "save_analysis",
    },
    "app/schemas/analysis_proposal.py": {
        "AIAnalysisProposal",
        "validate_action_constraints",
    },
}

for filename, wanted in targets.items():
    path = Path(filename)
    print(f"\n--- {filename} ---")

    if not path.is_file():
        print("FILE_NOT_FOUND")
        continue

    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    found = set()

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            if node.name in wanted:
                found.add(node.name)
                print(f"\n### {node.name} (line {node.lineno})")
                print(ast.get_source_segment(source, node))

    missing = wanted - found
    if missing:
        print("NOT_FOUND:", sorted(missing))

print("\n--- OUTPUT SANITIZER REFERENCES ---")
for filename in [
    "app/services/ai_analysis.py",
    "app/services/analysis_history.py",
    "app/routers/analysis.py",
]:
    path = Path(filename)
    if not path.is_file():
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        if any(word in line.lower() for word in (
            "sanitize", "model_validate", "model_dump",
            "summary", "reasoning", "save_analysis"
        )):
            print(f"{filename}:{number}: {line.strip()[:240]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
