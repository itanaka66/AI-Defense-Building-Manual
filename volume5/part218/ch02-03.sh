# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 2: An Allowlist of Expression Kinds
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 - <<'PY'
import ast
import pathlib
import difflib

p = pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
backup = pathlib.Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-expression-allowlist-20261219")
current = p.read_text()
original = backup.read_text()

ast.parse(current)
print("AST_PARSE_PASS")
print("LINES:", len(current.splitlines()))
print("DIFF:")
print("".join(difflib.unified_diff(
    original.splitlines(True),
    current.splitlines(True),
    fromfile="backup",
    tofile="current"
)))
PY
