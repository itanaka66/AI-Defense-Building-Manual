# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 3: The SSH Key for Moving Files
# Section: 3.2 The Structure of authorized_keys on pve
# Run on: pve
# Script 3 of chapter 3 in this part

echo "===== PVE: AUTHORIZED_KEYS SYMLINK INVESTIGATION ====="

AUTH="/root/.ssh/authorized_keys"

echo
echo "--- 1. Symlink target ---"
readlink "$AUTH"
readlink -e "$AUTH" || true

TARGET="$(readlink -e "$AUTH" || true)"

if [ -n "$TARGET" ]; then
    echo
    echo "--- 2. Target metadata ---"
    namei -l "$AUTH"
    stat -c '%F %A %a %U:%G %s bytes %n' "$TARGET"

    echo
    echo "--- 3. Registered public key presence ---"
    if grep -Fq \
      'AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh+H4+A/6FGitHwN+VTVTiUTT/f' \
      "$TARGET"; then
        echo "PUBLIC_KEY_PRESENT=YES"
    else
        echo "PUBLIC_KEY_PRESENT=NO"
    fi

    echo
    echo "--- 4. Matching key fingerprint ---"
    awk '
      $0 ~ /AAAAC3NzaC1lZDI1NTE5AAAAIOFOZUEp31Bgv68F0Xh\+H4\+A\/6FGitHwN\+VTVTiUTT\/f/ {
        print $2, $3
      }
    ' "$TARGET" | ssh-keygen -lf - 2>/dev/null ||
      echo "FINGERPRINT_EXTRACTION_FAILED"
fi

echo
echo "--- 5. PVE SSH key management references ---"
grep -RIl --exclude='authorized_keys' \
  'authorized_keys' /etc/ssh /etc/pve 2>/dev/null |
  head -20

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
