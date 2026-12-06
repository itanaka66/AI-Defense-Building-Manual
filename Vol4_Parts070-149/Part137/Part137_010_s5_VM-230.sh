# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit principal column to the execution verification API test DB
# Changes: only the shadow's test_execution_verification_api.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_api.py")
source = path.read_text()

old = '''                target_id TEXT NOT NULL,
                reason TEXT
            );
'''
new = '''                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
            );
'''

if source.count(old) != 1:
    raise SystemExit("対象のaudit_logs fixtureが一意に見つからないため中止")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"バックアップが既に存在するため中止: {backup}")

shutil.copy2(path, backup)
path.write_text(source.replace(old, new, 1))

print("Execution Verification APIテストfixtureを更新しました")
print(f"バックアップ: {backup}")
PY
