# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 4: Checks Before the First Run
# Section: 4.1 Backups and Destination
# Run on: pve
# Script 1 of chapter 4 in this part

echo "===== 1. NFS MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== 2. POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql -maxdepth 2 -type d \
  \( -path '*/daily/*' -o -path '*/weekly/*' -o -path '*/monthly/*' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== POSTGRESQL CHECKSUM VERIFICATION ====="
for f in /mnt/pve/backup/postgresql/daily/*/SHA256SUMS; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    (cd "$(dirname "$f")" && sha256sum -c SHA256SUMS)
  fi
done

echo
echo "===== 3. LXC 109 BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/vzdump-lxc-109-* 2>/dev/null

echo
echo "===== LXC 109 ARCHIVE INTEGRITY ====="
for f in /mnt/pve/backup/dump/vzdump-lxc-109-*.tar.zst; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    zstd -t "$f"
    echo "ZSTD_EXIT=$?"
  fi
done

echo
echo "===== 4. TRUENAS ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | [
  "NAME=\(.name)",
  "CREATED=\(.creation // "unknown")",
  "REFER=\(.refer // "unknown")"
] | join(" | ")'
