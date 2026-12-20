# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 2: Why NFS Was Not Mounted
# Section: 2.1 TrueNAS and the Logs
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== NFS KERNEL LOG ====="
journalctl -k --since "2026-11-23 01:30:00" --no-pager \
  | grep -Ei 'nfs|rpc|mount|not responding|timed out|server' \
  | tail -n 150

echo
echo "===== NFS SYSTEMD MOUNT LOG ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso

echo
echo "===== NFS CLIENT MOUNT STATUS ====="
if command -v nfsstat >/dev/null 2>&1; then
  nfsstat -m
else
  echo "nfsstat command not installed"
fi

echo
echo "===== NFS CLIENT SERVER STATE ====="
for f in /proc/fs/nfsfs/servers /proc/fs/nfsfs/volumes; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    cat "$f"
  else
    echo "$f not available"
  fi
done
