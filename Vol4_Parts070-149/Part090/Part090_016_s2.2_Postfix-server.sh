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
