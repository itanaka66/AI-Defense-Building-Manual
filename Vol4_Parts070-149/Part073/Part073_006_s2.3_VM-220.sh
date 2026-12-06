set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT FILE ====="
systemctl cat ai-defense-relay.service

echo
echo "===== 2. CREDENTIAL DIRECTIVE METADATA ====="
systemctl show ai-defense-relay.service \
  -p LoadCredential -p LoadCredentialEncrypted \
  -p User -p Group -p EnvironmentFiles \
  --no-pager

echo
echo "===== 3. SYSTEMD VERSION ====="
systemd --version | head -n 1

echo
echo "===== 4. RELAY SOURCE FIELD ALLOWLIST ====="
sed -n '18,30p' /opt/ai-defense-relay/relay.py

echo
echo "===== READ-ONLY CREDENTIAL CONFIGURATION REVIEW COMPLETE ====="
