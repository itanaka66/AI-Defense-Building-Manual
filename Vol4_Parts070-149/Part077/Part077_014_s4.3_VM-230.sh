cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

p = Path("app/api/approvals.py")
s = p.read_text(encoding="utf-8")

broken = r'''result = decide_action(\n            str(proposal_id), decision, actor,\n            request.reason if request is not None else None,\n        )'''
fixed = '''result = decide_action(
            str(proposal_id),
            decision,
            actor,
            request.reason if request is not None else None,
        )'''

if s.count(broken) != 1:
    raise SystemExit("Expected malformed block not found exactly once; no change made")

p.write_text(s.replace(broken, fixed), encoding="utf-8")
print("SYNTAX_BLOCK_FIXED=YES")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python3 -m py_compile \
    app/services/analysis_history.py \
    app/services/action_approval.py \
    app/api/approvals.py \
    tests/test_action_approval.py
echo "COMPILE_EXIT=$?"

echo
echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    tests.test_action_approval -v
TARGETED_EXIT=$?
echo "TARGETED_EXIT=$TARGETED_EXIT"

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    discover -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts

echo
echo "TARGETED_EXIT=$TARGETED_EXIT"
echo "FULL_TEST_EXIT=$FULL_EXIT"
