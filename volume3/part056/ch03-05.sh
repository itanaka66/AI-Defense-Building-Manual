# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 3: The Network Boundary
# Section: 3.3 SSH
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== VM230: SSH SERVICE RUNTIME CONFIGURATION AUDIT ====="

echo
echo "--- 1. SSH service unit ---"
systemctl cat ssh.service

echo
echo "--- 2. SSH service effective properties ---"
systemctl show ssh.service \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p ExecStart \
  -p ExecStartPre \
  -p RuntimeDirectory \
  -p RuntimeDirectoryMode \
  -p User \
  -p Group \
  --no-pager

echo
echo "--- 3. Runtime privilege separation directory ---"
if [ -e /run/sshd ]; then
    stat -c '%A %U:%G %n' /run/sshd
else
    echo "/run/sshd DOES NOT EXIST"
fi

echo
echo "--- 4. SSH configuration include order ---"
grep -nE '^[[:space:]]*(Include|Match|Port|AddressFamily|ListenAddress|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KbdInteractiveAuthentication|AuthenticationMethods)' \
  /etc/ssh/sshd_config \
  /etc/ssh/sshd_config.d/*.conf 2>/dev/null

echo
echo "--- 5. SSH socket activation dependencies ---"
systemctl list-dependencies ssh.socket --no-pager

echo
echo "SSH_CONFIGURATION_CHANGED=NO"
echo "RUNTIME_DIRECTORY_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
