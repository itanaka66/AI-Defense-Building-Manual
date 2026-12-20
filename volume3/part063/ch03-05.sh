# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 3: The SSH Key for Moving Files
# Section: 3.3 Registering the Public Key
# Run on: pve
# Script 5 of chapter 3 in this part

echo "===== PVE: DIRECT PMXCFS AUTHORIZED KEY REGISTRATION ====="

set -eu

TARGET="/etc/pve/priv/authorized_keys"
KEY_BLOB='AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f'
KEY_LINE='restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f vm230-fss-key-transfer-20261124'

echo
echo "--- 1. Pre-write checks ---"
test -f "$TARGET"
test "$(stat -c '%U' "$TARGET")" = root

if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "KEY_ALREADY_PRESENT=YES"
else
    printf '%s\n' "$KEY_LINE" >> "$TARGET"
    echo "DIRECT_APPEND=EXECUTED"
fi

echo
echo "--- 2. Immediate persistence check ---"
if grep -Fq "$KEY_BLOB" "$TARGET"; then
    echo "IMMEDIATE_READBACK=PASS"
else
    echo "IMMEDIATE_READBACK=FAIL"
    exit 1
fi

echo
echo "--- 3. File metadata after write ---"
stat -c 'size=%s modify=%y change=%z inode=%i' "$TARGET"

echo
echo "--- 4. Key fingerprint ---"
ssh-keygen -lf "$TARGET" |
    grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s'

echo
echo "--- 5. Re-read through PVE symlink ---"
grep -Fq "$KEY_BLOB" /root/.ssh/authorized_keys
echo "SYMLINK_READBACK=PASS"

echo
echo "EXISTING_KEYS_REMOVED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SSH_SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
