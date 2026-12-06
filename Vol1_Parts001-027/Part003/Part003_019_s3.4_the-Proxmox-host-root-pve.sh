qm guest exec 220 -- bash -c '
echo "===== PSQL CLIENT ====="
command -v psql || true

echo
echo "===== PSQL VERSION ====="
psql --version 2>/dev/null || true

echo
echo "===== CERTIFICATE READ ACCESS ====="
test -r /etc/ssl/certs/postgresql-server-ca.pem \
  && echo "OK: certificate is readable" \
  || echo "ERROR: certificate is not readable"
'
