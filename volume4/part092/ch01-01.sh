# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 1: Running the Worker with SMTP Disabled
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SMTP CONFIG FILE PERMISSION ====="
stat -c 'owner=%U group=%G mode=%a' /etc/ai-defense-manager/smtp.env
runuser -u ai-defense -- test -r /etc/ai-defense-manager/smtp.env \
  && echo "SMTP_ENV_READABLE=YES" \
  || { echo "SMTP_ENV_READABLE=NO"; exit 1; }

echo
echo "===== SMTP DISABLED WORKER TEST ====="
runuser -u ai-defense -- /bin/bash -c '
  set -a
  . /etc/ai-defense-manager/smtp.env
  set +a

  if [ "$AIDM_SMTP_ENABLED" != "false" ]; then
    echo "SAFETY_ABORT: SMTP is not disabled"
    exit 20
  fi

  exec /opt/ai-defense-manager/venv/bin/python \
    -m app.cli.notification_worker \
    --db-path /opt/ai-defense-manager/data/ai-defense.db \
    --limit 1
'
echo "WORKER_EXIT_CODE=$?"
