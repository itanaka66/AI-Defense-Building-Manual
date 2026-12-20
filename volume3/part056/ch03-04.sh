# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 3: The Network Boundary
# Section: 3.3 SSH
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== VM230: SSH SYSTEMD SOCKET ACTIVATION AUDIT ====="

echo
echo "--- 1. SSH-related units ---"
systemctl list-units --all --no-legend | grep -E 'ssh|sshd' || true

echo
echo "--- 2. SSH socket status ---"
systemctl status ssh.socket sshd.socket --no-pager 2>&1

echo
echo "--- 3. SSH socket unit configuration ---"
systemctl cat ssh.socket sshd.socket 2>&1

echo
echo "--- 4. Socket properties ---"
for UNIT in ssh.socket sshd.socket; do
    echo "[$UNIT]"
    systemctl show "$UNIT" \
      -p LoadState -p ActiveState -p SubState \
      -p Listen -p BindIPv6Only -p Triggers \
      --no-pager 2>/dev/null
done

echo
echo "--- 5. SSH daemon binary and configuration validation ---"
command -v sshd
/usr/sbin/sshd -t 2>&1
echo "SSHD_CONFIG_TEST_EXIT=$?"

echo
echo "--- 6. Effective SSH configuration ---"
/usr/sbin/sshd -T 2>&1 | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods) '
echo "SSHD_EFFECTIVE_CONFIG_PIPE_EXIT=${PIPESTATUS[0]}"

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "SOCKET_CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
