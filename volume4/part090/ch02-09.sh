# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.3 Binding the Sender
# Run on: Postfix server
# Script 9 of chapter 2 in this part

echo "===== SENDER MAP FILES ====="
ls -l /etc/postfix/sender_login /etc/postfix/sender_login.db

echo
echo "===== MAP LOOKUP ====="
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login
postmap -q app-sender@easywrider.com hash:/etc/postfix/sender_login

echo
echo "===== POSTFIX SERVICE STATUS ====="
systemctl is-active postfix
