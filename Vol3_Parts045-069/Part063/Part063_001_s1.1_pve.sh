echo "===== PVE: FSS VERIFICATION KEY DESTINATION PREFLIGHT ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. Network addresses ---"
ip -brief address

echo
echo "--- 3. SSH service state ---"
systemctl show ssh.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null ||
systemctl show sshd.service \
  -p ActiveState -p SubState -p MainPID 2>/dev/null

echo
echo "--- 4. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 5. Root directory permissions ---"
stat -c '%A %a %U:%G %n' /root

echo
echo "FSS_KEY_TRANSFERRED=NO"
echo "FILES_CREATED=NO"
echo "CONFIGURATION_MODIFIED=NO"
