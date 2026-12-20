# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 3: The SSH Key for Moving Files
# Section: 3.2 The Structure of authorized_keys on pve
# Run on: pve
# Script 4 of chapter 3 in this part

echo "===== PVE: PMXCFS AND CLUSTER AUTHORIZED KEYS AUDIT ====="

echo
echo "--- 1. Cluster status ---"
pvecm status 2>&1

echo
echo "--- 2. PVE cluster filesystem service ---"
systemctl show pve-cluster.service \
  -p ActiveState -p SubState -p MainPID -p Result

echo
echo "--- 3. pmxcfs mount ---"
findmnt -T /etc/pve -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 4. Authorized keys file metadata ---"
stat -c '%F %A %a %U:%G %s bytes %n' \
  /etc/pve/priv/authorized_keys

echo
echo "--- 5. Authorized key fingerprints (no key contents) ---"
ssh-keygen -lf /etc/pve/priv/authorized_keys 2>/dev/null ||
  echo "AUTHORIZED_KEYS_FINGERPRINT_READ=FAIL"

echo
echo "--- 6. Recent pmxcfs messages ---"
journalctl -u pve-cluster.service --since "-15 minutes" \
  --no-pager -o cat | tail -30

echo
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
