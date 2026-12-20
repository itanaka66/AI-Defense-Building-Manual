# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 4: Moving the Verification Key
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: SECURE FSS VERIFICATION KEY ESCROW TO PVE ====="

set -eu

SOURCE="/root/fss-verification-key-20261124.txt"
DEST="root@192.168.0.240:/root/fss-verification-key-20261124.txt"
REMOTE="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Source file preflight ---"
test -f "$SOURCE"
test "$(stat -c '%U:%G' "$SOURCE")" = "root:root"
test "$(stat -c '%a' "$SOURCE")" = "600"
echo "SOURCE_FILE=PASS"
echo "SOURCE_SIZE=$(stat -c '%s' "$SOURCE")"

echo
echo "--- 2. Destination preflight ---"
if ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 "test ! -e '$REMOTE'"; then
    echo "DESTINATION_ABSENT=YES"
else
    echo "DESTINATION_ALREADY_EXISTS_OR_CHECK_FAILED"
    exit 1
fi

echo
echo "--- 3. Transfer with source permissions preserved ---"
scp -p \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    "$SOURCE" "$DEST"

echo
echo "--- 4. Remote ownership and permission enforcement ---"
ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "chown root:root '$REMOTE' && chmod 600 '$REMOTE' && test \"\$(stat -c '%U:%G:%a' '$REMOTE')\" = 'root:root:600' && echo REMOTE_PERMISSIONS=PASS"

echo
echo "--- 5. SHA-256 comparison (key contents not displayed) ---"
LOCAL_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
REMOTE_HASH="$(ssh -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    root@192.168.0.240 \
    "sha256sum '$REMOTE'" | awk '{print $1}')"

if [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "SHA256_MATCH=PASS"
else
    echo "SHA256_MATCH=FAIL"
    exit 1
fi

echo
echo "LOCAL_SOURCE_RETAINED=YES"
echo "FSS_VERIFICATION_KEY_ESCROW=PASS"
echo "JOURNALD_RESTARTED=NO"
echo "FSS_SEALING_ACTIVATION_VERIFIED=NO"
