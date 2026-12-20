# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 250 — Chapter 1: Expired Claims
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import shutil
from pathlib import Path

path = Path("app/services/firewall_claim_transport.py")
test_path = Path("tests/test_firewall_inspect_worker.py")

source = path.read_text(encoding="utf-8")
old = '''            WHERE c.status = 'claimed'
            ORDER BY c.claimed_at, c.operation_id
            LIMIT ?
            """,
            (limit,),
'''
new = '''            WHERE c.status = 'claimed'
            ORDER BY
                CASE
                    WHEN a.status = 'registered'
                     AND a.request_digest = c.request_digest
                     AND typeof(c.claimed_at) = 'integer'
                     AND typeof(c.lease_expires_at) = 'integer'
                     AND c.claimed_at <= ?
                     AND c.lease_expires_at > ?
                     AND e.operation_id IS NULL
                     AND t.operation_id IS NULL
                    THEN 0
                    ELSE 1
                END,
                c.claimed_at,
                c.operation_id
            LIMIT ?
            """,
            (now, now, limit),
'''
assert source.count(old) == 1, "worker SQL target mismatch"

test_source = test_path.read_text(encoding="utf-8")
old_assert = '        self.assertEqual(result["expired"], 1)\n'
new_assert = '        self.assertEqual(result["expired"], 0)\n'
assert test_source.count(old_assert) == 1, "test assertion target mismatch"

for target in (path, test_path):
    backup = target.with_name(target.name + ".bak-eligible-priority")
    assert not backup.exists(), f"backup already exists: {backup}"
    shutil.copy2(target, backup)
    print("BACKUP_CREATED", backup.name)

source = source.replace(old, new)
test_source = test_source.replace(old_assert, new_assert)

ast.parse(source)
ast.parse(test_source)

for target, content in ((path, source), (test_path, test_source)):
    tmp = target.with_name(target.name + ".tmp")
    tmp.write_text(content, encoding="utf-8")
    ast.parse(tmp.read_text(encoding="utf-8"))
    tmp.replace(target)

print("ELIGIBLE_CLAIM_PRIORITY_ADDED")
print("AST_PARSE_PASS")
PY
