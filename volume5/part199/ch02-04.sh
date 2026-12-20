# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.3 Creating a Candidate
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import ast
import pathlib

p = pathlib.Path("/tmp/firewall_authorization_db.schema-candidate.py")
s = p.read_text()
old = 'r"CHECK\\\\s*\\\\(\\\\s*lease_expires_at\\\\s*>\\\\s*claimed_at\\\\s*\\\\)"'
new = 'r"CHECK\\s*\\(\\s*lease_expires_at\\s*>\\s*claimed_at\\s*\\)"'
assert s.count(old) == 1, "EXPECTED_PATTERN_NOT_UNIQUE"
s = s.replace(old, new, 1)
ast.parse(s)
p.write_text(s)
print("REGEX_CORRECTED")
print("AST_PARSE_PASS")
print("PRODUCTION_SOURCE_UNCHANGED")
PY
