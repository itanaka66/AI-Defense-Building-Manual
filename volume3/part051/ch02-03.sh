# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.2 The CA That VM 230 Trusts
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: RELAY CREDENTIAL FILE AVAILABILITY ====="

echo
echo "--- Credential directory ---"
if [ -d /etc/ai-defense-manager/credentials ]; then
    stat -c 'directory owner=%U:%G mode=%a' \
      /etc/ai-defense-manager/credentials
else
    echo "CREDENTIAL_DIRECTORY=MISSING"
fi

echo
echo "--- Expected CA certificate ---"
if [ -f /etc/ai-defense-manager/credentials/relay-ca.crt ]; then
    stat -c 'CA owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-ca.crt
    openssl x509 \
      -in /etc/ai-defense-manager/credentials/relay-ca.crt \
      -noout -subject -issuer -fingerprint -sha256
else
    echo "RELAY_CA_FILE=MISSING"
fi

echo
echo "--- Expected API token file (contents hidden) ---"
if [ -f /etc/ai-defense-manager/credentials/relay-api.token ]; then
    stat -c 'TOKEN_FILE owner=%U:%G mode=%a size=%s' \
      /etc/ai-defense-manager/credentials/relay-api.token
else
    echo "RELAY_TOKEN_FILE=MISSING"
fi

echo
echo "--- Service credential-related metadata (values excluded) ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p LoadCredential -p LoadCredentialEncrypted

echo
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
