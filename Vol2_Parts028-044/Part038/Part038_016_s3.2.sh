echo "===== NFS KERNEL MESSAGES ====="
dmesg -T | grep -iE 'nfs|rpc|memory|alloc' | tail -60

echo "===== MEMORY STATUS ====="
free -h

echo "===== NFS CLIENT STATUS ====="
nfsstat -c
