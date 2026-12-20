# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.1 Creating the Settings File
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -e
umask 077

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import getpass
import os
import shlex
from pathlib import Path

path = Path("/etc/ai-defense-manager/smtp.env")
if path.exists():
    raise SystemExit("ERROR: smtp.env already exists; refusing to overwrite")

username = "app-sender@smtp-relay.easywrider.com"
password = getpass.getpass("SMTP AUTH password (input hidden): ")
if not password:
    raise SystemExit("ERROR: empty password")

values = {
    "AIDM_SMTP_ENABLED": "false",
    "AIDM_SMTP_HOST": "192.168.0.155",
    "AIDM_SMTP_PORT": "587",
    "AIDM_SMTP_USERNAME": username,
    "AIDM_SMTP_PASSWORD": password,
    "AIDM_SMTP_FROM": "noreply@easywrider.com",
    "AIDM_SMTP_TO": "test@gmail.com",
    "AIDM_SMTP_TIMEOUT_SECONDS": "15",
}

content = "".join(f"{k}={shlex.quote(v)}\n" for k, v in values.items())
fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o640)
with os.fdopen(fd, "w") as f:
    f.write(content)

os.chown(path, 0, __import__("grp").getgrnam("ai-defense").gr_gid)
os.chmod(path, 0o640)
print("SMTP_ENV_FILE_CREATED=YES")
print("SMTP_ENABLED=false")
print("PASSWORD_SAVED=YES (hidden)")
PY

echo
echo "===== FILE PERMISSIONS ====="
stat -c '%U:%G %a %n' /etc/ai-defense-manager/smtp.env
