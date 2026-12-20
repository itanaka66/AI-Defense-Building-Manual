# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 3: The First Backup
# Section: 3.2 Checking the Saved Files
# Run on: pve
# Script 2 of chapter 3 in this part

BACKUP="/mnt/pve/backup/postgresql/daily/2026-11-22"
WEEKLY="/mnt/pve/backup/postgresql/weekly/2026-W47"

echo "===== BACKUP FILE PERMISSIONS ====="
find "$BACKUP" -maxdepth 1 -type f -printf '%M %u:%g %s %f\n' | sort

echo
echo "===== SHA256 VERIFICATION ====="
(
  cd "$BACKUP" && sha256sum -c SHA256SUMS
)
echo "SHA256_EXIT=$?"

echo
echo "===== DATABASE DUMP READABILITY ====="
for file in "$BACKUP"/*.dump; do
  name=$(basename "$file")
  if pct exec 109 -- runuser -u postgres -- pg_restore --list < "$file" >/dev/null 2>&1; then
    echo "RESTORE_LIST_OK: $name"
  else
    echo "RESTORE_LIST_FAILED: $name"
  fi
done

echo
echo "===== DATABASE DUMP COUNT ====="
find "$BACKUP" -maxdepth 1 -type f -name '*.dump' | wc -l

echo
echo "===== WEEKLY HARDLINK CHECK ====="
stat -c '%i %h %n' "$BACKUP/globals.sql" "$WEEKLY/globals.sql"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer 2>&1
systemctl is-active pg-logical-backup.timer 2>&1
