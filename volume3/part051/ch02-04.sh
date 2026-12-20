# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.3 The Original CA File on VM 220
# Run on: VM 220
# Script 4 of chapter 2 in this part

echo "===== VM220: INTERNAL CA CERTIFICATE FINGERPRINT AUDIT ====="

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Credential directory path ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    echo "CREDENTIAL_DIRECTORY=AVAILABLE"
    find "$CRED_DIR" -maxdepth 1 -type f -printf '%f\n' | sort
else
    echo "CREDENTIAL_DIRECTORY=NOT_AVAILABLE"
fi

echo
echo "--- Public certificate fingerprints in credential directory ---"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
    find "$CRED_DIR" -maxdepth 1 -type f \
      \( -iname '*.crt' -o -iname '*.pem' -o -iname '*ca*' \) \
      ! -iname '*key*' -print0 |
    while IFS= read -r -d '' cert; do
        echo "CERTIFICATE_FILE=$(basename "$cert")"
        openssl x509 -in "$cert" -noout \
          -subject -issuer -fingerprint -sha256 2>/dev/null
    done
fi

echo
echo "--- Relay systemd credential declarations (paths only) ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*(LoadCredential|LoadCredentialEncrypted)=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "PRIVATE_KEY_CONTENT_DISPLAYED=NO"
echo "TOKEN_CONTENT_DISPLAYED=NO"
echo "INDEXER_PASSWORD_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
