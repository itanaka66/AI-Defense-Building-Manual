python3 - <<'PY'
from pathlib import Path
import shutil

p = Path("/etc/ssh/sshd_config")
s = p.read_text()
marker = "# Restricted transfer account for AI Defense Relay\n"
if s.count(marker) != 1:
    raise SystemExit("ERROR: expected exactly one transfer block marker")

backup = p.with_name("sshd_config.before-ai-defense-transfer-cleanup")
shutil.copy2(p, backup)

start = s.index(marker)
updated = s[:start].rstrip() + "\n"
p.write_text(updated)
print("BACKUP:", backup)
PY
sshd -t && echo "SSHD_CONFIG_SYNTAX_OK"
