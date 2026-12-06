pct exec 109 -- bash -c '
CERT=/etc/ssl/certs/ssl-cert-snakeoil.pem
KEY=/etc/ssl/private/ssl-cert-snakeoil.key

echo "===== SELF-SIGNED CERTIFICATE VALIDATION ====="
openssl verify -CAfile "$CERT" "$CERT"

echo
echo "===== DNS NAME VALIDATION ====="
openssl x509 -in "$CERT" \
  -noout -checkhost postgresql.neomedia.mydns.jp

echo
echo "===== CERTIFICATE PUBLIC KEY HASH ====="
openssl x509 -in "$CERT" -pubkey -noout \
  | openssl pkey -pubin -outform DER \
  | sha256sum

echo
echo "===== PRIVATE KEY PUBLIC KEY HASH ====="
openssl pkey -in "$KEY" -pubout -outform DER \
  | sha256sum
'
