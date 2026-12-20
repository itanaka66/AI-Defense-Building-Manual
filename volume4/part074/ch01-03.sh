# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.1 How the Indexer Search Works
# Run on: VM 220
# Script 3 of chapter 1 in this part

set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT CREDENTIAL MAPPINGS ====="
systemctl cat ai-defense-relay.service |
  sed -E \
    -e 's/(LoadCredentialEncrypted?=)[^: ]+:[^ ]+/\1[CREDENTIAL_MAPPING_REDACTED]/g' \
    -e 's/(Environment=).*$/\1[REDACTED]/'

echo
echo "===== 2. SYSTEMD CREDENTIAL SOURCE METADATA ====="
systemctl show ai-defense-relay.service \
  -p FragmentPath -p DropInPaths -p User -p Group \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager |
  sed -E 's/(LoadCredentialEncrypted?=).*/\1[REDACTED]/'

echo
echo "===== 3. CREDENTIAL SOURCE FILE EXISTENCE ====="
for f in /etc/credstore /etc/credstore.encrypted; do
  if [ -d "$f" ]; then
    find "$f" -maxdepth 1 -type f \
      \( -name '*relay*' -o -name '*indexer*' \) \
      -printf '%p OWNER=%u:%g MODE=%m SIZE=%s\n'
  fi
done

echo
echo "===== CREDENTIAL MAPPING INSPECTION COMPLETE ====="
