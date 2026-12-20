# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 2: Separating the Destination and the Certificate Name
# Section: 2.2 Settings and the Worker
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== CONFIGURATION CLASS ====="
sed -n '1,75p' app/core/config.py

echo
echo "===== WORKER CONFIG REFERENCES ====="
grep -n 'smtp_' app/services/notification_worker.py
