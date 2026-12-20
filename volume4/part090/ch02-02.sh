# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.1 The Current Settings
# Run on: Postfix server
# Script 2 of chapter 2 in this part

echo "===== POSTFIX RELAY POLICY CHECK ====="
postconf -h mynetworks | tr ' ' '\n' | grep -E '^192\.168\.0\.221(/32)?$' \
  && echo "AIDM_VM_RELAY_ALLOWED=YES" \
  || echo "AIDM_VM_RELAY_ALLOWED=NO"

echo
echo "===== EFFECTIVE RELAY RESTRICTIONS ====="
postconf -h smtpd_relay_restrictions
postconf -h smtpd_recipient_restrictions

echo
echo "===== SUBMISSION SERVICE CONFIG ====="
postconf -M | grep -E '^(submission|587)/'
