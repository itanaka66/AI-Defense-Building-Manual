# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 3: The SSH Key for Moving Files
# Section: 3.1 Creating the Key on VM 230
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== VM230: GENERATE TEMPORARY PVE TRANSFER KEY ====="

KEY="/root/.ssh/id_ed25519_pve_fss"

if [ -e "$KEY" ] || [ -e "$KEY.pub" ]; then
    echo "KEY_PATH_ALREADY_EXISTS=ABORT"
    exit 1
fi

umask 077
ssh-keygen -q -t ed25519 -a 100 -N "" \
    -C "vm230-fss-key-transfer-20261124" \
    -f "$KEY" || exit 1

chmod 600 "$KEY"
chmod 644 "$KEY.pub"

echo
echo "--- Key metadata (private content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$KEY" "$KEY.pub"

echo
echo "--- Public key fingerprint ---"
ssh-keygen -lf "$KEY.pub"

echo
echo "--- Public key (safe to register on PVE) ---"
cat "$KEY.pub"

echo
echo "PRIVATE_KEY_DISPLAYED=NO"
echo "PRIVATE_KEY_TRANSFERRED=NO"
echo "PVE_AUTHORIZED_KEYS_MODIFIED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
