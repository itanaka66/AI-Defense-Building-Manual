# Run on: ai-defense-manager VM
# Run as: root
# Purpose: propagate the authenticated principal from the approval API to the service
# Changes: only the shadow's approvals.py. A pre-change copy is saved

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
import shutil

path = Path("/var/tmp/ai-defense-manager-shadow/app/api/approvals.py")
source = path.read_text()

old = '''            decision,
            actor,
            request.reason if request is not None else None,
'''
new = '''            decision,
            actor,
            identity["principal_id"],
            request.reason if request is not None else None,
'''

if source.count(old) != 1:
    raise SystemExit("サービス呼び出し箇所が一意に見つからないため変更中止")

backup = path.with_name(path.name + ".pre-audit-principal")
if backup.exists():
    raise SystemExit(f"バックアップが既に存在するため中止: {backup}")

shutil.copy2(path, backup)
path.write_text(source.replace(old, new, 1))

print("Shadow承認APIを更新しました")
print(f"バックアップ: {backup}")
PY
