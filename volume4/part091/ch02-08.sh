# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.4 All Tests and Loading
# Run on: VM 230
# Script 8 of chapter 2 in this part

cd /opt/ai-defense-manager
set -e

echo "===== FULL TEST SUITE ====="
TEST_LOG="$(mktemp)"
if /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v >"$TEST_LOG" 2>&1; then
    tail -n 8 "$TEST_LOG"
else
    tail -n 60 "$TEST_LOG"
    rm -f "$TEST_LOG"
    exit 1
fi
rm -f "$TEST_LOG"

echo
echo "===== SMTP SETTINGS LOAD CHECK ====="
set -a
. /etc/ai-defense-manager/smtp.env
set +a

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.config import Settings

s = Settings()
print(f"SMTP_ENABLED={s.smtp_enabled}")
print(f"SMTP_HOST_CONFIGURED={bool(s.smtp_host)}")
print(f"SMTP_PORT={s.smtp_port}")
print(f"SMTP_USERNAME_CONFIGURED={bool(s.smtp_username)}")
print(f"SMTP_PASSWORD_CONFIGURED={bool(s.smtp_password)}")
print(f"SMTP_FROM_CONFIGURED={bool(s.smtp_from)}")
print(f"SMTP_TO_CONFIGURED={bool(s.smtp_to)}")
print(f"SMTP_TLS_SERVER_NAME={s.smtp_tls_server_name}")
print(f"SMTP_TIMEOUT_SECONDS={s.smtp_timeout_seconds}")
PY
