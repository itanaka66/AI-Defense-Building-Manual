qm guest exec 220 -- bash -c '
set -e

CERT=/tmp/postgresql-server-ca.pem

timeout 10 openssl s_client \
  -starttls postgres \
  -connect 192.168.0.151:5432 \
  -servername postgresql.neomedia.mydns.jp \
  -showcerts </dev/null 2>/dev/null \
  | sed -n "/-----BEGIN CERTIFICATE-----/,/-----END CERTIFICATE-----/p" \
  > "$CERT"

echo "===== RECEIVED CERTIFICATE ====="
openssl x509 -in "$CERT" -noout -subject -issuer

echo
echo "===== SHA256 FINGERPRINT ====="
openssl x509 -in "$CERT" -noout -fingerprint -sha256
'
