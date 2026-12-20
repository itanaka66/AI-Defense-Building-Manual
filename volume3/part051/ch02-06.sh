# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.4 Matching Fingerprints and Signatures
# Run on: VM 220
# Script 6 of chapter 2 in this part

echo "===== VM220: RELAY CA CRYPTOGRAPHIC VERIFICATION ====="

CA=/etc/credstore/ai-defense-relay-ca

PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

echo
echo "--- Relay CA file metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s' "$CA"

echo
echo "--- Relay CA identity and fingerprint ---"
openssl x509 -in "$CA" -noout \
  -subject -issuer -serial -fingerprint -sha256

echo
echo "--- Server certificate verification against Relay CA ---"
openssl verify -CAfile "$CA" "$CRED_DIR/server-cert"

echo
echo "--- Server certificate fingerprint ---"
openssl x509 -in "$CRED_DIR/server-cert" -noout -fingerprint -sha256

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
