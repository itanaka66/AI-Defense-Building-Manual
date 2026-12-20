# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 3: The Network Boundary
# Section: 3.3 SSH
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: SSH EXPOSURE AND AUTHENTICATION AUDIT ====="

echo
echo "--- 1. SSH effective authentication settings ---"
sshd -T 2>/dev/null | grep -E \
'^(port|addressfamily|listenaddress|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods|allowusers|allowgroups|denyusers|denygroups) '

echo
echo "--- 2. SSH configuration files (security settings only) ---"
grep -RniE \
'^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods|AllowUsers|AllowGroups|DenyUsers|DenyGroups|ListenAddress|Port)[[:space:]]' \
/etc/ssh/sshd_config /etc/ssh/sshd_config.d 2>/dev/null

echo
echo "--- 3. Current SSH connections ---"
ss -tnp state established '( sport = :22 or dport = :22 )'

echo
echo "--- 4. SSH service status ---"
systemctl is-active ssh.service 2>/dev/null || \
systemctl is-active sshd.service 2>/dev/null

echo
echo "--- 5. SSH listening sockets ---"
ss -lntp '( sport = :22 )'

echo
echo "--- 6. Proxmox guest firewall configuration visibility ---"
if command -v systemd-detect-virt >/dev/null 2>&1; then
    systemd-detect-virt
fi

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "FIREWALL_CONFIGURATION_CHANGED=NO"
