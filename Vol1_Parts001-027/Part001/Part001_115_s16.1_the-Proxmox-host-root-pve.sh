pct exec 109 -- bash -c '
echo "===== OS ====="
cat /etc/os-release

echo "===== MEMORY ====="
free -h

echo "===== CPU ====="
nproc

echo "===== POSTGRESQL SERVICE ====="
systemctl is-active postgresql

echo "===== POSTGRESQL VERSION ====="
psql --version

echo "===== NETWORK ====="
ip -br addr
'
