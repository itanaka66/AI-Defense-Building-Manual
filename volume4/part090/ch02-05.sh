# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.2 The Sender Address and the Authentication User
# Run on: Postfix server
# Script 5 of chapter 2 in this part

echo "===== SENDER LOGIN MAP FILE ====="
ls -l /etc/postfix/sender_login*
echo
echo "===== MAP SOURCE (SAFE) ====="
if [ -f /etc/postfix/sender_login ]; then
  sed -E 's/^[[:space:]]*([^[:space:]]+)[[:space:]]+([^[:space:]]+).*/\1 -> \2/' \
    /etc/postfix/sender_login
else
  echo "SOURCE_FILE_NOT_FOUND"
fi
echo
echo "===== SUBMISSION SENDER POLICY ====="
postconf -P | grep -E '^submission/inet/(smtpd_sender_login_maps|smtpd_sender_restrictions)='
