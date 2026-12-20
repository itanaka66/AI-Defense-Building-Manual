# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.2 Settings and the Worker
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager
set -e

BACKUP="/root/aidm-smtp-worker-tls-$(date +%Y%m%d-%H%M%S)"
mkdir -m 700 "$BACKUP"
cp -a app/core/config.py "$BACKUP/"
cp -a app/services/notification_worker.py "$BACKUP/"
cp -a tests/test_notification_worker.py "$BACKUP/"
cp -a /etc/ai-defense-manager/smtp.env "$BACKUP/smtp.env"

echo "BACKUP=$BACKUP"

 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

config = Path("app/core/config.py")
s = config.read_text()
old = '    smtp_timeout_seconds: int = Field(default=15, ge=1, le=60)\n'
new = old + '    smtp_tls_server_name: str | None = None\n'
assert s.count(old) == 1
config.write_text(s.replace(old, new))

worker = Path("app/services/notification_worker.py")
s = worker.read_text()
old = '                timeout=settings.smtp_timeout_seconds,\n'
new = old + '                tls_server_name=settings.smtp_tls_server_name,\n'
assert s.count(old) == 1
worker.write_text(s.replace(old, new))

tests = Path("tests/test_notification_worker.py")
s = tests.read_text()
old = '        self.cfg.smtp_timeout_seconds = 15\n'
new = old + '        self.cfg.smtp_tls_server_name = "smtp-relay.easywrider.com"\n'
assert s.count(old) == 1
s = s.replace(old, new)

old = '        send.assert_called_once()\n'
new = (
    '        send.assert_called_once()\n'
    '        self.assertEqual(\n'
    '            send.call_args.kwargs["tls_server_name"],\n'
    '            "smtp-relay.easywrider.com",\n'
    '        )\n'
)
assert s.count(old) == 1
tests.write_text(s.replace(old, new))

env = Path("/etc/ai-defense-manager/smtp.env")
content = env.read_text()
key = "AIDM_SMTP_TLS_SERVER_NAME="
lines = [line for line in content.splitlines() if line.startswith(key)]
if lines:
    content = "\n".join(
        key + "smtp-relay.easywrider.com"
        if line.startswith(key) else line
        for line in content.splitlines()
    ) + "\n"
else:
    content = content.rstrip("\n") + "\n" + key + "smtp-relay.easywrider.com\n"
env.write_text(content)
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo
echo "===== WORKER AND SMTP TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker -v

echo
echo "===== SMTP ENV KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== SMTP ENV FILE PERMISSIONS ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
