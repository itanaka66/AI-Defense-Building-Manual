# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.2 Can UID 100000 Write?
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== UID/GID 100000 WRITE ACCESS TEST ====="
TEST_FILE="/mnt/pve/backup/dump/.uid100000-write-test-$(date +%s)"

setpriv --reuid=100000 --regid=100000 --clear-groups \
  -- sh -c 'umask 077; printf "UID 100000 NFS permission test\n" > "$1"' \
  sh "$TEST_FILE"
WRITE_EXIT=$?

echo "UID100000_WRITE_EXIT=$WRITE_EXIT"

if [ "$WRITE_EXIT" -eq 0 ]; then
  echo "===== TEST FILE OWNER ====="
  stat -c '%A %a %U:%G uid=%u gid=%g %n' "$TEST_FILE"

  echo
  echo "===== REMOVE TEST FILE ====="
  rm -f "$TEST_FILE"
  echo "TEST_FILE_REMOVED=$?"
else
  echo "UID 100000 cannot create a file in the dump directory."
fi

echo
echo "===== DUMP DIRECTORY TIMESTAMPS ====="
stat -c 'birth=%w modify=%y change=%z access=%x %n' \
  /mnt/pve/backup/dump

echo
echo "===== NFS4 ACL TOOL AVAILABILITY ====="
if command -v nfs4_getfacl >/dev/null 2>&1; then
  nfs4_getfacl /mnt/pve/backup/dump
else
  echo "nfs4_getfacl is not installed"
fi

echo
echo "===== VERIFY EXISTING BACKUP ARCHIVE REMAINS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
