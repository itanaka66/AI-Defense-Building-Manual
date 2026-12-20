# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.5 Can Hard Links Be Created on NFS?
# Run on: pve
# Script 7 of chapter 7 in this part

echo "===== NFS MOUNT DETECTION ====="
findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE
if findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE |
   grep -Fq '192.168.0.254:/mnt/backup nfs'; then
  echo "MOUNT_CHECK=PASS"
else
  echo "MOUNT_CHECK=FAIL"
fi

echo
echo "===== NFS HARDLINK TEST ====="
TEST_FILE="/mnt/pve/backup/.pg-hardlink-test-$$"
LINK_FILE="${TEST_FILE}.link"

cleanup_test() {
  rm -f -- "$TEST_FILE" "$LINK_FILE"
}
trap cleanup_test EXIT

printf 'temporary hardlink test\n' > "$TEST_FILE"

if ln "$TEST_FILE" "$LINK_FILE"; then
  stat -c 'inode=%i links=%h file=%n' "$TEST_FILE" "$LINK_FILE"
  if [ "$(stat -c '%i' "$TEST_FILE")" = "$(stat -c '%i' "$LINK_FILE")" ]; then
    echo "HARDLINK_TEST=PASS"
  else
    echo "HARDLINK_TEST=FAIL"
  fi
else
  echo "HARDLINK_TEST=FAIL"
fi

cleanup_test
trap - EXIT

echo
echo "===== TEST FILE CLEANUP ====="
if [ ! -e "$TEST_FILE" ] && [ ! -e "$LINK_FILE" ]; then
  echo "CLEANUP=PASS"
else
  echo "CLEANUP=FAIL"
fi
