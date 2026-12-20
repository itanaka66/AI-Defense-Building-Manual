# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 240 — Chapter 2: Compatibility Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast

p = Path('tests/test_firewall_inspect_cross_system.py')
source = p.read_text(encoding='utf-8')

old = """spec = importlib.util.spec_from_file_location('lxc401_firewall_inspect_signing', SIGNING_MODULE_PATH)
if spec is None or spec.loader is None:
    raise RuntimeError('LXC401_SIGNING_MODULE_LOAD_FAILED')
lxc401_signing = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lxc401_signing)"""

new = """from importlib.machinery import SourceFileLoader
loader = SourceFileLoader('lxc401_firewall_inspect_signing', str(SIGNING_MODULE_PATH))
spec = importlib.util.spec_from_loader(loader.name, loader)
if spec is None:
    raise RuntimeError('LXC401_SIGNING_MODULE_SPEC_FAILED')
lxc401_signing = importlib.util.module_from_spec(spec)
loader.exec_module(lxc401_signing)"""

assert source.count(old) == 1, 'EXPECTED_IMPORT_BLOCK_NOT_UNIQUE'
updated = source.replace(old, new, 1)
ast.parse(updated, filename=str(p))
p.write_text(updated, encoding='utf-8')
print('SOURCE_PATCHED_AST_PARSE_PASS')
PY
