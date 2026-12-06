cd /opt/ai-defense-manager

echo "===== CONFIGURATION CLASS ====="
sed -n '1,75p' app/core/config.py

echo
echo "===== WORKER CONFIG REFERENCES ====="
grep -n 'smtp_' app/services/notification_worker.py
