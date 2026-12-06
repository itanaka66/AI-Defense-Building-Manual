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
