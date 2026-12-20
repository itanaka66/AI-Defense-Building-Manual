# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.2 The Sender Address and the Authentication User
# Run on: Postfix server
# Script 7 of chapter 2 in this part

echo "===== SES AUTH CONFIG (SECRET-FREE) ====="
postconf -n | grep -E '^(relayhost|smtp_sasl_auth_enable|smtp_sasl_password_maps|smtp_sasl_security_options|smtp_tls_security_level|smtp_tls_CAfile|smtp_tls_CApath|sender_dependent_relayhost_maps)'

echo
echo "===== SES RELATED CONFIG FILES ====="
grep -RIlE 'amazonaws\.com|easywrider\.com' /etc/postfix \
  --exclude='*.db' --exclude='sasl_passwd' --exclude='sasl_passwd.db' \
  --exclude='sender_login' 2>/dev/null

echo
echo "===== SES SENDER DOMAIN STATUS ====="
echo "Please confirm in Amazon SES whether easywrider.com is verified."
