# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 38 — Chapter 6: Allowing Writes as root
# Section: 6.2 Write Test
# Run on: pve
# Script 2 of chapter 6 in this part

TEST_FILE="/mnt/pve/backup/.pve-root-write-test-20261122"

echo "===== NFS WRITE TEST ====="
if [ -e "$TEST_FILE" ]; then
  echo "TEST_ABORTED: test file already exists"
else
  printf 'Proxmox root NFS write test\n' > "$TEST_FILE"
  WRITE_RC=$?
  echo "WRITE_EXIT=$WRITE_RC"

  if [ "$WRITE_RC" -eq 0 ]; then
    echo "===== READ BACK TEST ====="
    cat "$TEST_FILE"

    echo "===== FILE OWNERSHIP ====="
    stat -c 'owner=%U:%G uid=%u gid=%g mode=%a' "$TEST_FILE"

    echo "===== CLEANUP ====="
    rm -f "$TEST_FILE"
    echo "REMOVE_EXIT=$?"
    if [ ! -e "$TEST_FILE" ]; then
      echo "CLEANUP_VERIFIED"
    else
      echo "CLEANUP_FAILED"
    fi
  fi
fi
