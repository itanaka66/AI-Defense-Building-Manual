echo "===== NFS CLIENT UTILITIES ====="
command -v mount.nfs
command -v nfsstat

echo "===== EXISTING NFS MOUNTS ====="
findmnt -t nfs,nfs4
