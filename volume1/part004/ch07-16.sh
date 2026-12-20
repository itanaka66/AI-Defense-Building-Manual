# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.5 Checking the inode Fix
# Run on: security-core VM 220 (root)
# Script 16 of chapter 7 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
source = path.read_text(encoding="utf-8")
tree = ast.parse(source)

run_func = next(
    node for node in tree.body
    if isinstance(node, ast.FunctionDef) and node.name == "run"
)

run_source = ast.get_source_segment(source, run_func)

checks = {
    "fstat after rotation open": "os.fstat(new_handle.fileno())",
    "incomplete state uses actual inode": "save_state(new_stat.st_ino, 0)",
    "EOF state uses actual inode": run_source.count(
        "save_state(new_stat.st_ino, 0)"
    ) == 2,
    "active inode uses actual inode": run_source.count(
        "active_inode = new_stat.st_ino"
    ) == 2,
}

for name, result in checks.items():
    passed = result if isinstance(result, bool) else result in run_source
    print(f"{name}: {'PASS' if passed else 'FAIL'}")
    if not passed:
        raise SystemExit(1)

print("ROTATION INODE STATIC CHECK: PASS")
PY
