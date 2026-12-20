# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 3: Adding import re
# Section: 3.3 Testing Only the Masking Step Separately
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== VM220: ISOLATED SANITIZER UNIT TEST ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

allowed = [
    node for node in tree.body
    if isinstance(node, ast.Assign)
    and any(
        isinstance(target, ast.Name) and target.id == "ALLOWED_FIELDS"
        for target in node.targets
    )
]

sanitizers = [
    node for node in tree.body
    if isinstance(node, ast.FunctionDef)
    and node.name == "sanitize_alert"
]

if len(allowed) != 1 or len(sanitizers) != 1:
    raise RuntimeError("Could not uniquely locate sanitizer dependencies")

isolated = ast.Module(
    body=[
        ast.Import(names=[ast.alias(name="re")]),
        allowed[0],
        sanitizers[0],
    ],
    type_ignores=[],
)
ast.fix_missing_locations(isolated)

namespace = {}
exec(compile(isolated, str(path), "exec"), namespace)

sample = {
    "timestamp": "2026-11-23T00:00:00Z",
    "rule": {
        "id": "5710",
        "level": 5,
        "groups": ["syslog", "authentication"],
        "description": "synthetic test event",
    },
    "decoder": {"name": "test-decoder"},
    "agent": {"id": "001"},
    "full_log": "MUST_NOT_BE_INCLUDED",
    "data": {"secret": "MUST_NOT_BE_INCLUDED"},
}

result = namespace["sanitize_alert"](sample)

assert result is not None, "Valid synthetic event was rejected"
assert set(result).issubset(set(namespace["ALLOWED_FIELDS"]))
assert "full_log" not in result
assert "data" not in result
assert result["rule.groups"] == ["syslog", "authentication"]

print("SANITIZER_VALID_EVENT=PASS")
print("ALLOWLIST_ONLY=PASS")
print("SENSITIVE_FIELDS_EXCLUDED=PASS")
print("SYNTHETIC_VALUES_DISPLAYED=NO")
PY

echo
echo "===== SOURCE INTEGRITY ====="
python3 -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"
sha256sum relay.py
stat -c 'owner=%U:%G mode=%a size=%s' relay.py

echo "SERVICE_RESTARTED=NO"
echo "LIVE_INDEXER_REQUESTED=NO"
