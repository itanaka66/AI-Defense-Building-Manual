# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SMTP NOTIFICATION IMPLEMENTATION ====="
sed -n '1,240p' app/services/smtp_notification.py

echo
echo "===== SMTP CONFIGURATION ====="
grep -n -A18 -B4 'smtp_enabled' app/core/config.py

echo
echo "===== SMTP TESTS ====="
sed -n '1,260p' tests/test_smtp_notification.py

echo
echo "===== SYSTEMD HISTORY DROP-IN ====="
for f in /etc/systemd/system/ai-defense-dependency-monitor.service.d/*.conf; do
  [ -f "$f" ] || continue
  echo "--- $f"
  sed -n '1,100p' "$f"
done
