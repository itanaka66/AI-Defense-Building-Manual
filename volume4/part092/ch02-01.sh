# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.1 The Normal Flow
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== SMTP ENV SAFETY ====="
if grep -Eq '^AIDM_SMTP_ENABLED=false$' /etc/ai-defense-manager/smtp.env; then
  echo "SMTP_DISABLED_IN_ENV=YES"
else
  echo "SMTP_DISABLED_IN_ENV=NO"
fi

echo
echo "===== WORKER FILE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/ai-defense-manager/app/cli/notification_worker.py \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== TEST RUNNER VERSION ====="
/opt/ai-defense-manager/venv/bin/python --version

echo
echo "===== WORKER UNIT/TIMER EXISTENCE ====="
systemctl list-unit-files --no-legend \
  'ai-defense-notification-worker*' 2>/dev/null || true
