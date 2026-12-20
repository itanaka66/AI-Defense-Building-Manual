# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 4: Can We Write?
# Section: 4.2 First Write Test
# Run on: pve
# Script 2 of chapter 4 in this part

TEST_FILE="/mnt/pve/backup/.pve-nfs-write-test-20261122"

echo "===== NFS WRITE TEST ====="
if [ -e "$TEST_FILE" ]; then
  echo "TEST_ABORTED: test file already exists"
else
  printf 'Proxmox NFS write test\n' > "$TEST_FILE"
  echo "WRITE_EXIT=$?"

  echo "===== READ BACK TEST ====="
  printf 'Proxmox NFS write test\n' | cmp -s - "$TEST_FILE"
  echo "VERIFY_EXIT=$?"

  echo "===== DELETE TEST FILE ====="
  rm -f -- "$TEST_FILE"
  echo "DELETE_EXIT=$?"

  echo "===== FINAL CHECK ====="
  if [ ! -e "$TEST_FILE" ]; then
    echo "TEST_FILE_REMOVED"
  else
    echo "WARNING: TEST_FILE_REMAINS"
  fi
fi
