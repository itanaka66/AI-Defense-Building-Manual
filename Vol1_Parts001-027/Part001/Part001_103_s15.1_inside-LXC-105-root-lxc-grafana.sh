echo "===== OS ====="
cat /etc/os-release

echo "===== MEMORY ====="
free -h

echo "===== CPU ====="
nproc

echo "===== IP ====="
ip -br addr
