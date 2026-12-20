# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 3: Mounting Read-Only
# Section: 3.3 Trying Again
# Run on: pve
# Script 4 of chapter 3 in this part

strace -f -s 256 -o /tmp/nfs-mount-trace.log \
  mount -v -t nfs \
  -o ro,vers=3,proto=tcp,timeo=10,retrans=1 \
  192.168.0.254:/mnt/backup \
  /mnt/pve/backup

echo "===== MOUNT RESULT ====="
findmnt /mnt/pve/backup

echo "===== FAILED SYSTEM CALLS ====="
grep -E 'mount\(|ENOMEM|EFAULT|EINVAL|ENODEV|EPERM' /tmp/nfs-mount-trace.log | tail -40
