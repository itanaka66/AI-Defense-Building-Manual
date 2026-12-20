# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 5: Testing with Synthetic Events
# Section: 5.2 Checking the Diff
# Run on: VM 230
# Script 2 of chapter 5 in this part

echo "===== FINAL SOURCE DIFF REVIEW ====="
cd /opt/ai-defense-manager

echo
echo "--- WAZUH RELAY DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/wazuh_relay.py
echo "WAZUH_DIFF_EXIT=$?"

echo
echo "--- AI ANALYSIS DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py \
  app/services/ai_analysis.py
echo "AI_ANALYSIS_DIFF_EXIT=$?"

echo
echo "--- SANITIZER UNCHANGED CHECK ---"
cmp -s \
  /var/backups/ai-defense-manager/20261123-031115/app/services/event_sanitizer.py \
  app/services/event_sanitizer.py
echo "SANITIZER_UNCHANGED=$?"

echo
echo "===== IMPORT AND CALL-SITE CHECK ====="
venv/bin/python - <<'PY'
import ast
import importlib

modules = (
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
)

for name in modules:
    importlib.import_module(name)
    print(f"IMPORT={name}:PASS")

from pathlib import Path

source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
tree = ast.parse(source)

calls = []
for node in ast.walk(tree):
    if isinstance(node, ast.Call):
        if isinstance(node.func, ast.Name) and node.func.id == "_build_event_payload":
            calls.append(node)

print(f"AI_PAYLOAD_HELPER_CALLS={len(calls)}")
if len(calls) != 1:
    raise RuntimeError("Expected exactly one AI payload helper call")

print("IMPORT_AND_CALLSITE=PASS")
PY

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
