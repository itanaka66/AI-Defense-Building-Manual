cd /opt/ai-defense-manager

echo "===== SETTINGS CLASS ====="
sed -n '1,100p' app/core/config.py

echo
echo "===== WORKER TESTS ====="
sed -n '1,280p' tests/test_notification_worker.py

echo
echo "===== SMTP SETTINGS FILE METADATA ====="
stat -c 'mode=%a owner=%U:%G size=%s' /etc/ai-defense-manager/smtp.env

echo
echo "===== SMTP ENVIRONMENT KEY NAMES ONLY ====="
sed -n 's/^[[:space:]]*\(AIDM_[A-Z0-9_]*\)=.*/\1=<hidden>/p' \
  /etc/ai-defense-manager/smtp.env
