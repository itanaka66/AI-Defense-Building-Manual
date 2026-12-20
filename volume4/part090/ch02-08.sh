# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.3 Binding the Sender
# Run on: Postfix server
# Script 8 of chapter 2 in this part

set -e

echo "===== BACKUP ====="
BACKUP="/root/sender-login-backup-$(date +%Y%m%d-%H%M%S)"
install -m 600 /etc/postfix/sender_login "$BACKUP"
echo "BACKUP=$BACKUP"

echo
echo "===== ADD SENDER MAPPING ====="
if ! grep -qE '^noreply@easywrider\.com[[:space:]]' /etc/postfix/sender_login; then
  printf '%s\n' \
    'noreply@easywrider.com app-sender@smtp-relay.easywrider.com' \
    >> /etc/postfix/sender_login
fi

postmap hash:/etc/postfix/sender_login
chmod 600 /etc/postfix/sender_login
chown root:root /etc/postfix/sender_login

echo
echo "===== VERIFY MAP ====="
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login \
  | sed 's/.*/MAPPING_PRESENT=YES/'
postmap -q app-sender@easywrider.com hash:/etc/postfix/sender_login \
  | sed 's/.*/EXISTING_MAPPING_PRESERVED=YES/'
