python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/lib/wazuh-collector/collector.py")
source = path.read_text()

old = '''                if entry.is_dir(follow_symlinks=False):
                    pending.append(Path(entry.path))
                    continue
'''

new = '''                if entry.is_dir(follow_symlinks=False):
                    if entry.name.startswith("."):
                        continue
                    pending.append(Path(entry.path))
                    continue
'''

count = source.count(old)
if count != 1:
    raise SystemExit(f"安全確認失敗: 対象コードが {count} 件。変更していません")

path.write_text(source.replace(old, new, 1))
print("修正完了: 隠しディレクトリを探索対象から除外")
PY
