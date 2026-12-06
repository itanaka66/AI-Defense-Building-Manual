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
