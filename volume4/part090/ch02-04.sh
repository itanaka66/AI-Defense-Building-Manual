# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.2 The Sender Address and the Authentication User
# Run on: Postfix server
# Script 4 of chapter 2 in this part

echo "===== SENDER LOGIN MAP ====="
postconf -h smtpd_sender_login_maps
postmap -q noreply@easywrider.com hash:/etc/postfix/sender_login \
  || echo "SENDER_MAPPING_NOT_FOUND"

echo
echo "===== SASL USER DATABASE ====="
if command -v sasldblistusers2 >/dev/null 2>&1; then
  sasldblistusers2 2>/dev/null | sed -E 's/([^:]+): userPassword.*/\1: [PASSWORD HIDDEN]/'
else
  echo "sasldblistusers2 NOT INSTALLED"
fi

echo
echo "===== SASL DATABASE CONFIG ====="
postconf -h smtpd_sasl_local_domain
postconf -h smtpd_sasl_path
