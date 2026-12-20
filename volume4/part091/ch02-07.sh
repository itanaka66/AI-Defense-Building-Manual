# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.3 Fixing the Newlines in the Environment File
# Run on: VM 230
# Script 7 of chapter 2 in this part

set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/etc/ai-defense-manager/smtp.env")
s = p.read_text()

bad = r"\nAIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com\n"
good = "\nAIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com\n"

assert s.count(bad) == 1, "The expected invalid appended part is not exactly one place"
s = s.replace(bad, good)
p.write_text(s)

assert s.splitlines().count(
    "AIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com"
) == 1
PY

chown root:ai-defense /etc/ai-defense-manager/smtp.env
chmod 640 /etc/ai-defense-manager/smtp.env

echo "===== ENVIRONMENT KEYS ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env

echo
echo "===== TLS NAME VALIDATION ====="
grep -qx 'AIDM_SMTP_TLS_SERVER_NAME=smtp-relay.easywrider.com' \
  /etc/ai-defense-manager/smtp.env \
  && echo "TLS_SERVER_NAME=OK"

echo
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env
