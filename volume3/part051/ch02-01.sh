# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.1 The Server Certificate
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== VM220: RELAY SERVER CERTIFICATE AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory availability ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    echo "SERVER_CERTIFICATE=AVAILABLE"
else
    echo "SERVER_CERTIFICATE=NOT_AVAILABLE"
fi

echo
echo "--- Server certificate public metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    openssl x509 -in "$CRED_DIR/server-cert" -noout \
      -subject -issuer -serial -dates -ext subjectAltName
else
    echo "CERTIFICATE_METADATA=NOT_CHECKED"
fi

echo
echo "--- Certificate file metadata ---"
if [ -n "$CRED_DIR" ] && [ -r "$CRED_DIR/server-cert" ]; then
    stat -c 'owner=%U:%G mode=%a size=%s' "$CRED_DIR/server-cert"
fi

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "API_TOKEN_DISPLAYED=NO"
echo "INDEXER_CREDENTIALS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
