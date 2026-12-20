# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 2: Connecting to TrueNAS over NFS
# Section: 2.4 NFS Client and Server
# Run on: pve
# Script 4 of chapter 2 in this part

echo "===== NFS CLIENT UTILITIES ====="
command -v mount.nfs
command -v nfsstat

echo "===== EXISTING NFS MOUNTS ====="
findmnt -t nfs,nfs4
