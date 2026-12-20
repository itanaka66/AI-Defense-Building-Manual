# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 3: Modules and Data Flow
# Section: 3.1 Source Layout
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== AI DEFENSE MANAGER SOURCE STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "SecurityEvent",
    "WazuhAnalysisRequest",
    "AIAnalysisRequest",
    "AIAnalysisProposal",
    "analyze_wazuh_events_api_v1_wazuh_analyze_post",
    "get_wazuh_events_api_v1_wazuh_events_get",
    "create_analysis_api_v1_analysis_post",
}

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            source = path.read_text(encoding="utf-8")
            tree = ast.parse(source)
        except Exception as exc:
            print(f"PARSE_ERROR_FILE={path.relative_to(root)} TYPE={type(exc).__name__}")
            continue

        for node in ast.walk(tree):
            if isinstance(node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
                if node.name in targets:
                    kind = type(node).__name__
                    print(
                        f"DEFINITION={node.name} "
                        f"KIND={kind} "
                        f"FILE={path.relative_to(root)} "
                        f"LINE={node.lineno}"
                    )

        for node in ast.walk(tree):
            if isinstance(node, (ast.Import, ast.ImportFrom)):
                names = []
                if isinstance(node, ast.Import):
                    names = [x.name for x in node.names]
                else:
                    names = [node.module or ""] + [x.name for x in node.names]

                joined = " ".join(names).lower()
                if any(x in joined for x in (
                    "sqlalchemy", "sqlite", "psycopg",
                    "asyncpg", "qdrant", "wazuh"
                )):
                    print(
                        f"RELEVANT_IMPORT_FILE={path.relative_to(root)} "
                        f"LINE={node.lineno} "
                        f"MODULE_CATEGORY="
                        f"{','.join(x for x in ('sqlalchemy','sqlite','postgresql','qdrant','wazuh') if x in joined)}"
                    )

print("SOURCE_CODE_CONTENT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
