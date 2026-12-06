pct exec 109 -- bash -c '
echo "===== CERTIFICATE SAN ====="
openssl x509 \
  -in /etc/ssl/certs/ssl-cert-snakeoil.pem \
  -noout -ext subjectAltName

echo
echo "===== CERTIFICATE FINGERPRINT ====="
openssl x509 \
  -in /etc/ssl/certs/ssl-cert-snakeoil.pem \
  -noout -fingerprint -sha256

echo
echo "===== PRIVATE KEY PERMISSIONS ====="
stat -c "%U:%G %a %n" \
  /etc/ssl/private/ssl-cert-snakeoil.key

echo
echo "===== POSTGRESQL SSL GROUP ====="
id postgres
'
