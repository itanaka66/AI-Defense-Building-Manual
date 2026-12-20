# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 2: Creating VM 240 for Verification
# Section: 2.6 Checking SSH
# Run on: VM 240
# Script 7 of chapter 2 in this part

echo "===== VM240: SSH TRANSFER READINESS CHECK ====="

echo
echo "--- 1. SSH service status ---"
systemctl status ssh --no-pager -l
echo
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 2. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 3. SSH host key fingerprints ---"
for KEY in /etc/ssh/ssh_host_*_key.pub; do
    [ -f "$KEY" ] && ssh-keygen -lf "$KEY"
done

echo
echo "--- 4. Transfer destination directory ---"
if [ -d /root ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a' /root
fi

echo
echo "--- 5. Existing target files ---"
for FILE in \
  /root/fss-independent-system-20261124.journal \
  /root/fss-verification-key-20261124.txt; do
    if [ -e "$FILE" ]; then
        stat -c 'EXISTS PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$FILE"
    else
        echo "NOT_PRESENT: $FILE"
    fi
done

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FILES_MODIFIED=NO"
echo "SECRETS_DISPLAYED=NO"
