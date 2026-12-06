python3 - <<'PY'
import os
import stat
from pathlib import Path

p = Path("/var/ossec/logs/alerts")
for path in (Path("/var/ossec"), Path("/var/ossec/logs"), p, p / "alerts.json"):
    try:
        s = path.lstat()
        print(
            f"{path}: "
            f"type={'symlink' if stat.S_ISLNK(s.st_mode) else 'regular' if stat.S_ISREG(s.st_mode) else 'directory' if stat.S_ISDIR(s.st_mode) else 'other'} "
            f"owner={s.st_uid}:{s.st_gid} "
            f"mode={stat.S_IMODE(s.st_mode):04o}"
        )
    except OSError as e:
        print(f"{path}: {type(e).__name__}")
PY
