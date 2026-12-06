python3 - <<'PY'
import ast
import importlib.util
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")

source = path.read_text(encoding="utf-8")
ast.parse(source)
print("AST SYNTAX: PASS")

spec = importlib.util.spec_from_file_location(
    "collector_import_safety_test",
    str(path),
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

print("IMPORT WITHOUT RUN: PASS")
print("TEST MODULE:", module.__name__)
PY
