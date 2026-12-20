# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 3: Designing the Classification
# Section: 3.3 The Input Boundary
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== SECURITY EVENT INPUT AND AI BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "schemas/security_event.py",
    "schemas/analysis.py",
    "schemas/analysis_proposal.py",
    "api/analysis.py",
    "api/wazuh.py",
    "services/ai_analysis.py",
]

for relative in targets:
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef):
            if node.name in {
                "SecurityEvent",
                "AIAnalysisRequest",
                "AIAnalysisProposal",
            }:
                print(ast.unparse(node)[:6500])

        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "create_analysis",
                "analyze_wazuh_events",
                "get_wazuh_events",
                "analyze_events",
            }:
                print(ast.unparse(node)[:6500])

print("\nCONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
