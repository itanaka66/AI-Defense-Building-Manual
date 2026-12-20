# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.2 Settings and the Worker
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== CONFIGURATION ====="
sed -n '1,65p' app/core/config.py

echo
echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== WORKER SMTP CALL REFERENCES ====="
grep -RIn 'send_notification(' app tests --include='*.py'
