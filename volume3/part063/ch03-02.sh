# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 63 — Chapter 3: The SSH Key for Moving Files
# Section: 3.2 The Structure of authorized_keys on pve
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== PVE: SSH ROOT AUTHENTICATION DIAGNOSTICS ====="

echo
echo "--- 1. Effective SSH authentication policy ---"
sshd -T -C user=root,addr=192.168.0.221,host=ai-defense-manager |
  grep -E '^(permitrootlogin|pubkeyauthentication|passwordauthentication|authorizedkeysfile|authenticationmethods|strictmodes|allowusers|denyusers) '

echo
echo "--- 2. Authorized keys metadata ---"
stat -c '%A %a %U:%G %n' \
  /root /root/.ssh /root/.ssh/authorized_keys

echo
echo "--- 3. Registered key fingerprint (matching key only) ---"
ssh-keygen -lf /root/.ssh/authorized_keys 2>/dev/null |
  grep 'eMxXY8eMoiEXClIBdttWHUZXJFYiPFR48m+y2hxQV1s' ||
  echo "EXPECTED_KEY_FINGERPRINT_NOT_FOUND"

echo
echo "--- 4. Recent SSH authentication log (sanitized) ---"
journalctl -u ssh.service --since "-10 minutes" --no-pager -o cat |
  tail -40 |
  sed -E 's/(Accepted|Failed) publickey for [^ ]+ from [^ ]+ port [0-9]+/\1 publickey [REDACTED]/g'

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "AUTHORIZED_KEYS_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
