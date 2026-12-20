# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 239 — Chapter 2: Fixing the Executor
# Run on: LXC401
# Script 3 of chapter 2 in this part

sudo /usr/bin/python3 - <<'PY'
from pathlib import Path
import ast

p = Path("/usr/local/libexec/firewall-executor")
source = p.read_text()

old = '''                or membership is not (
                    remaining is not None and remaining > 0
                )
'''
new = '''                or membership is not (remaining is not None)
'''
if source.count(old) != 1:
    raise SystemExit("SOURCE_ANCHOR_COUNT_INVALID")

updated = source.replace(old, new)
ast.parse(updated)
compile(updated, str(p), "exec")
p.write_text(updated)
print("MEMBERSHIP_PRESENCE_SEMANTICS_PATCHED_AST_PARSE_COMPILE_PASS")
PY
