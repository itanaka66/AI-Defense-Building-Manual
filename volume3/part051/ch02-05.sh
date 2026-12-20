# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 2: Checking the Certificate and CA
# Section: 2.3 The Original CA File on VM 220
# Run on: VM 220
# Script 5 of chapter 2 in this part

echo "===== VM220: RELAY CA SOURCE FILE AUDIT ====="

echo
echo "--- Candidate CA certificate files ---"
find /etc/credstore /etc/ssl /usr/local/share/ca-certificates \
  -maxdepth 3 -type f \
  \( -iname '*relay*ca*' -o -iname '*defense*ca*' -o -iname '*internal*ca*' \) \
  -printf '%p\n' 2>/dev/null

echo
echo "--- Systemd credential source declarations ---"
systemctl cat ai-defense-relay.service |
  grep -E '^[[:space:]]*LoadCredential(Encrypted)?=' |
  sed -E 's/:[^ ]*(token|password|key)[^ ]*/:<REDACTED>/Ig'

echo
echo "--- Server certificate issuer and SAN ---"
PID=$(systemctl show ai-defense-relay.service -p MainPID --value)
CRED_DIR=$(tr '\0' '\n' < "/proc/${PID}/environ" |
  sed -n 's/^CREDENTIALS_DIRECTORY=//p' | head -1)

openssl x509 -in "$CRED_DIR/server-cert" -noout \
  -issuer -subject -ext subjectAltName

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "CREDENTIAL_CONTENTS_DISPLAYED=NO"
echo "NETWORK_REQUEST=NO"
echo "CONFIGURATION_CHANGED=NO"
