echo "===== VM230: PVE SSH HOST KEY FINGERPRINT COMPARISON ====="

echo
echo "--- 1. Console-verified ED25519 fingerprint ---"
echo "SHA256:fK1KIJ/SzYtX7qbjGn1siW1vV2zIdpv9HdsR28wCFWA"

echo
echo "--- 2. Network-observed ED25519 fingerprint ---"
ssh-keyscan -T 5 -t ed25519 192.168.0.240 2>/dev/null |
    ssh-keygen -lf -

echo
echo "--- 3. Existing known_hosts entry ---"
ssh-keygen -F 192.168.0.240 \
    -f /root/.ssh/known_hosts 2>/dev/null ||
    echo "NO_EXISTING_IP_ENTRY"

echo
echo "KNOWN_HOSTS_MODIFIED=NO"
echo "SSH_AUTHENTICATION_ATTEMPTED=NO"
echo "FSS_KEY_TRANSFERRED=NO"
