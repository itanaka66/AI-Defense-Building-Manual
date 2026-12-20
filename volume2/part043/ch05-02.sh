# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 5: Making the Job's Temporary Directory Local
# Section: 5.3 Can the Namespace Read /var/tmp?
# Run on: pve
# Script 2 of chapter 5 in this part

echo "===== LOCAL TMPDIR NAMESPACE ACCESS TEST ====="
TEST_DIR="$(mktemp -d /var/tmp/lxc109-tmpdir-check.XXXXXX)"
TEST_FILE="$TEST_DIR/metadata-test"

if [ -d "$TEST_DIR" ]; then
    chmod 755 "$TEST_DIR"
    printf 'LXC109 temporary metadata access test\n' > "$TEST_FILE"
    chmod 644 "$TEST_FILE"

    echo "--- Host permissions ---"
    stat -c '%A %a %U:%G %n' "$TEST_DIR" "$TEST_FILE"

    echo
    echo "--- Read test from LXC unprivileged user namespace ---"
    lxc-usernsexec \
      -m u:0:100000:65536 \
      -m g:0:100000:65536 \
      -- sh -c 'test -r "$1" && cat "$1"' sh "$TEST_FILE"
    TEST_EXIT=$?
    echo "NAMESPACE_READ_EXIT=$TEST_EXIT"

    rm -f "$TEST_FILE"
    rmdir "$TEST_DIR"
    echo "TEST_CLEANUP=completed"
else
    echo "ERROR: Could not create local test directory."
fi

echo
echo "===== VERIFY JOB SETTINGS AGAIN ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== VERIFY NO BACKUP WAS STARTED BY THIS CHECK ====="
pgrep -af 'vzdump.*109' || echo "No matching vzdump process found."
