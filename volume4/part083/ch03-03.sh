# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 3: Building the Watch CLI
# Section: 3.2 Building and Testing It
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. PATCH RESULT VALIDATION ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/cli/execution_timeout_monitor.py")
s = p.read_text()

old = '''        timed_out = result["timed_out"]
        recovery_required = result["recovery_required"]

        if not isinstance(timed_out, list):
            raise TypeError("Invalid timeout result")
        if not isinstance(recovery_required, list):
            raise TypeError("Invalid recovery result")
'''

new = '''        if not isinstance(result, dict):
            raise TypeError("Invalid monitor result")

        if not {"timed_out", "recovery_required"}.issubset(result):
            raise TypeError("Missing monitor result fields")

        timed_out = result["timed_out"]
        recovery_required = result["recovery_required"]

        if not isinstance(timed_out, list):
            raise TypeError("Invalid timeout result")
        if not isinstance(recovery_required, list):
            raise TypeError("Invalid recovery result")
'''

if old not in s:
    raise SystemExit("PATCH_ABORTED: expected source block not found")

p.write_text(s.replace(old, new, 1))
print("PATCH_APPLIED")
PY

echo
echo "===== 2. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
    app/cli/execution_timeout_monitor.py \
    tests/test_execution_timeout_monitor.py
echo "COMPILE_EXIT=0"

echo
echo "===== 3. TARGETED TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
    -s tests -p 'test_execution_timeout_monitor.py' -v

echo
echo "===== 4. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p MainPID -p NRestarts
