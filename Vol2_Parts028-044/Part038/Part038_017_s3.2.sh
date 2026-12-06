echo "===== ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo "===== NFS TCP PORT ====="
nc -vz -w 3 192.168.0.254 2049

echo "===== MOUNTD TCP PORT ====="
nc -vz -w 3 192.168.0.254 708
