echo "===== VM230: HOST IDENTITY AND PVE ROUTE CHECK ====="

echo
echo "--- 1. Confirm execution host ---"
hostname
ip -brief address

echo
echo "--- 2. Route to PVE ---"
ip route get 192.168.0.240

echo
echo "--- 3. Existing SSH identity metadata ---"
for f in /root/.ssh/id_ed25519 /root/.ssh/id_rsa \
         /root/.ssh/known_hosts; do
    if [ -e "$f" ]; then
        stat -c '%A %a %U:%G %s bytes %n' "$f"
    else
        echo "ABSENT: $f"
    fi
done

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
