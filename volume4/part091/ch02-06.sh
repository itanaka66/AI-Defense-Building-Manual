# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.2 Settings and the Worker
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

tests = Path("tests/test_notification_worker.py")
s = tests.read_text()

old = '''        self.cfg.smtp_timeout_seconds = 15
'''
new = old + '''        self.cfg.smtp_tls_server_name = "smtp-relay.easywrider.com"
'''
assert s.count(old) == 1
s = s.replace(old, new)

old = '''        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()
'''
new = '''        self.assertIsNone(self.row()["lease_token"])
        send.assert_called_once()
        self.assertEqual(
            send.call_args.kwargs["tls_server_name"],
            "smtp-relay.easywrider.com",
        )
'''
assert s.count(old) == 1
tests.write_text(s.replace(old, new))

env = Path("/etc/ai-defense-manager/smtp.env")
content = env.read_text()
key = "AIDM_SMTP_TLS_SERVER_NAME="
assert key not in content
env.write_text(
    content.rstrip("\\n")
    + "\\n"
    + key
    + "smtp-relay.easywrider.com\\n"
)
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo "===== SMTP AND WORKER TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_smtp_notification \
  tests.test_notification_worker -v

echo
echo "===== ENVIRONMENT KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== ENVIRONMENT FILE PERMISSIONS ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
