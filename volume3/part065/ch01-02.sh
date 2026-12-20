# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 1: Moving the Sealed Journal to pve
# Section: 1.2 Moving It to pve
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: TRANSFER FSS ARCHIVE TO PVE ====="

ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
DEST="/root/fss-independent-system-20261124.journal"
SSH_KEY="/root/.ssh/id_ed25519_pve_fss"
KNOWN_HOSTS="/root/.ssh/known_hosts"

echo
echo "--- 1. Source archive preflight ---"
test -f "$ARCHIVE" || { echo "SOURCE_ARCHIVE_MISSING"; exit 1; }
stat -c 'SIZE=%s OWNER=%U:%G MODE=%a' "$ARCHIVE"

echo
echo "--- 2. Transfer archive to PVE ---"
scp -p \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  "$ARCHIVE" \
  "root@192.168.0.240:$DEST"
SCP_STATUS=$?
echo "SCP_EXIT_STATUS=$SCP_STATUS"

if [ "$SCP_STATUS" -ne 0 ]; then
    echo "TRANSFER_FAILED=YES"
    exit "$SCP_STATUS"
fi

echo
echo "--- 3. Compare source and destination SHA-256 ---"
LOCAL_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
REMOTE_HASH="$(ssh \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  root@192.168.0.240 \
  "sha256sum '$DEST' | awk '{print \$1}'")"
SSH_STATUS=$?

echo "LOCAL_SHA256=$LOCAL_HASH"
echo "REMOTE_SHA256=$REMOTE_HASH"
echo "REMOTE_CHECK_EXIT_STATUS=$SSH_STATUS"

if [ "$SSH_STATUS" -eq 0 ] && [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "TRANSFER_INTEGRITY=PASS"
else
    echo "TRANSFER_INTEGRITY=FAIL"
fi

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_JOURNAL_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
