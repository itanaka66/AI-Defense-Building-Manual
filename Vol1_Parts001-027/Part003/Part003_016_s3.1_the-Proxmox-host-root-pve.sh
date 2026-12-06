qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL TLS HANDSHAKE ====="

timeout 10 openssl s_client \
  -starttls postgres \
  -connect 192.168.0.151:5432 \
  -servername postgresql.neomedia.mydns.jp \
  -showcerts </dev/null 2>&1 \
  | grep -E "CONNECTED|subject=|issuer=|Protocol|Cipher|Verify return code|BEGIN CERTIFICATE|END CERTIFICATE"
'
