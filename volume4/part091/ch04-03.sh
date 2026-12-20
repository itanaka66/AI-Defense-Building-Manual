# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.1 The Current Monitoring Service
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== NOTIFICATION WORKER CLI ====="
sed -n '1,220p' app/cli/notification_worker.py

echo
echo "===== CLI MODULE FILE ====="
ls -l app/cli/notification_worker.py

echo
echo "===== OUTBOX SCHEMA ====="
sed -n '1,115p' app/services/notification_outbox.py

echo
echo "===== CREDENTIAL DIRECTORY PERMISSIONS ====="
namei -l /etc/ai-defense-manager/smtp.env
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== AI-DEFENSE USER ACCESS CHECK ====="
runuser -u ai-defense -- test -r /etc/ai-defense-manager/smtp.env \
  && echo "SMTP_ENV_READ=YES" || echo "SMTP_ENV_READ=NO"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data \
  && echo "DATA_DIR_WRITE=YES" || echo "DATA_DIR_WRITE=NO"
runuser -u ai-defense -- test -r /opt/ai-defense-manager/data/ai-defense.db \
  && echo "PRODUCTION_DB_READ=YES" || echo "PRODUCTION_DB_READ=NO"
runuser -u ai-defense -- test -w /opt/ai-defense-manager/data/ai-defense.db \
  && echo "PRODUCTION_DB_WRITE=YES" || echo "PRODUCTION_DB_WRITE=NO"

echo
echo "===== EXISTING WORKER TIMER / SERVICE ====="
systemctl list-unit-files --no-pager | grep -E 'notification-worker|notification' || true
