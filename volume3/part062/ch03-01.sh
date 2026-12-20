# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 3: Creating the FSS Keys
# Section: 3.1 Creating the Keys
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== VM230: GENERATE JOURNAL FSS KEY PAIR ====="

VERIFY_FILE="/root/fss-verification-key-20261124.txt"
ERROR_FILE="/root/fss-setup-diagnostics-20261124.txt"

echo
echo "--- 1. Pre-generation checks ---"

if [ -e "$VERIFY_FILE" ] || [ -e "$ERROR_FILE" ]; then
  echo "ABORT=TARGET_FILE_ALREADY_EXISTS"
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "ABORT=ROOT_REQUIRED"
  exit 1
fi

umask 077

echo "RUN_AS=root"
echo "INTERVAL=15min"
echo "FORCE_OVERWRITE=NO"

echo
echo "--- 2. Generate FSS keys ---"

journalctl --setup-keys --interval=15min \
  > "$VERIFY_FILE" 2> "$ERROR_FILE"
SETUP_STATUS=$?

chmod 600 "$VERIFY_FILE" "$ERROR_FILE"
chown root:root "$VERIFY_FILE" "$ERROR_FILE"

echo "SETUP_EXIT_STATUS=$SETUP_STATUS"

echo
echo "--- 3. Verification key file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$VERIFY_FILE"

echo
echo "--- 4. Diagnostic file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$ERROR_FILE"

echo
echo "--- 5. FSS-related journal file metadata ---"
find /var/log/journal -maxdepth 3 -type f \
  \( -iname '*fss*' -o -iname '*seal*' \) \
  -exec stat -c '%A %a %U:%G %s bytes %n' {} + \
  2>/dev/null || true

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_DELETED=NO"
echo "JOURNAL_VACUUM_EXECUTED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
