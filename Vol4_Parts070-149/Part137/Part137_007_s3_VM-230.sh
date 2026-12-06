# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the principal audit record in the approval integration tests
# Changes: only the shadow's test_approval_integration.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py")
source = path.read_text()

old_schema = '''                    target_id TEXT NOT NULL,
                    reason TEXT
                );
'''
new_schema = '''                    target_id TEXT NOT NULL,
                    reason TEXT,
                    actor_principal_id TEXT
                );
'''

old_select = '''                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs WHERE target_id=?",
'''
new_select = '''                "SELECT actor, action, target_type, target_id, reason, "
                "actor_principal_id FROM audit_logs WHERE target_id=?",
'''

old_assert = '''        self.assertEqual(audit[3], self.proposal_id)

        safe_reason = audit[4]
'''
new_assert = '''        self.assertEqual(audit[3], self.proposal_id)
        self.assertEqual(audit[5], "approval-operator")

        safe_reason = audit[4]
'''

old_rejection_query = '''                "SELECT p.status, a.decision, l.action, l.reason "
'''
new_rejection_query = '''                "SELECT p.status, a.decision, l.action, l.reason, "
                "l.actor_principal_id "
'''

old_rejection_assert = '''        self.assertEqual(row, ("rejected", "rejected", "action_rejected", None))
'''
new_rejection_assert = '''        self.assertEqual(
            row,
            (
                "rejected",
                "rejected",
                "action_rejected",
                None,
                "approval-operator",
            ),
        )
'''

replacements = (
    (old_schema, new_schema, "監査テーブルfixture"),
    (old_select, new_select, "承認監査SELECT"),
    (old_assert, new_assert, "承認Principal assertion"),
    (old_rejection_query, new_rejection_query, "却下監査SELECT"),
    (old_rejection_assert, new_rejection_assert, "却下Principal assertion"),
)

for old, new, label in replacements:
    if source.count(old) != 1:
        raise SystemExit(f"{label}が一意に見つからないため変更中止")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"バックアップが既に存在するため中止: {backup}")

shutil.copy2(path, backup)
updated = source
for old, new, _ in replacements:
    updated = updated.replace(old, new, 1)
path.write_text(updated)

print("Shadow承認統合テストを更新しました")
print(f"バックアップ: {backup}")
PY
