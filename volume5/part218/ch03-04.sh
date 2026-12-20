# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 3: Checking Inside match
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 - <<'PY'
import ast
import pathlib
import difflib

base = pathlib.Path("/usr/local/libexec/firewall-executor-test")
current = (base / "firewall_nftables.py").read_text()
backup = (base / "firewall_nftables.py.pre-match-validation-20261219").read_text()

ast.parse(current)
print("AST_PARSE_PASS")
print("LINES:", len(current.splitlines()))
print("DIFF:")
print("".join(difflib.unified_diff(
    backup.splitlines(True),
    current.splitlines(True),
    fromfile="backup",
    tofile="current"
)))
PY
