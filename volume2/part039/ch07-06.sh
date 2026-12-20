# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 7: The PostgreSQL Logical Backup Script
# Section: 7.4 Placing the Script
# Run on: pve
# Script 6 of chapter 7 in this part

cat > /usr/local/sbin/pg-logical-backup.sh <<'SCRIPT'
#!/bin/bash

# PostgreSQL logical backup for LXC 109
# Run as root on Proxmox host.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
umask 077

CTID=109
MOUNT=/mnt/pve/backup
BASE="$MOUNT/postgresql"
DAILY="$BASE/daily"
WEEKLY="$BASE/weekly"
MONTHLY="$BASE/monthly"
STAGING="$BASE/.staging"
LOCK=/run/lock/pg-logical-backup.lock

log() {
    printf '%s %s\n' "$(date '+%F %T %Z')" "$*"
}

fail() {
    log "ERROR: $*"
    exit 1
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fq '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK="$STAGING/${DATE}-$$"

[ ! -e "$FINAL" ] || fail "Daily backup already exists: $FINAL"

mkdir -m 700 "$WORK" || fail "Cannot create staging directory"

cleanup() {
    if [ -d "$WORK" ]; then
        rm -rf -- "$WORK"
    fi
}
trap cleanup EXIT

log "Starting PostgreSQL logical backup for LXC $CTID"

# Save global objects, including role password hashes.
pct exec "$CTID" -- runuser -u postgres -- \
    pg_dumpall --globals-only > "$WORK/globals.sql" ||
    fail "Global objects dump failed"

# Save database inventory.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "
        SELECT datname
        FROM pg_database
        WHERE datallowconn AND NOT datistemplate
        ORDER BY datname;
    " > "$WORK/database-list.txt" ||
    fail "Database inventory query failed"

[ -s "$WORK/database-list.txt" ] ||
    fail "Database inventory is empty"

# Save PostgreSQL version.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "SELECT version();" \
    > "$WORK/postgresql-version.txt" ||
    fail "PostgreSQL version query failed"

# Save extension inventory.
while IFS= read -r db; do
    [ -n "$db" ] || continue

    case "$db" in
        *[!A-Za-z0-9_-]*)
            fail "Unexpected database name: $db"
            ;;
    esac

    {
        printf '%s\t' "$db"
        pct exec "$CTID" -- runuser -u postgres -- \
            psql -X -At -F $'\t' -d "$db" -c \
            "SELECT extname, extversion FROM pg_extension ORDER BY extname;" ||
            fail "Extension query failed for $db"
    } >> "$WORK/extensions.tsv" ||
        fail "Cannot write extension inventory"

    log "Dumping database: $db"
    pct exec "$CTID" -- runuser -u postgres -- \
        pg_dump -Fc -d "$db" > "$WORK/${db}.dump" ||
        fail "Database dump failed: $db"

    [ -s "$WORK/${db}.dump" ] ||
        fail "Database dump is empty: $db"

done < "$WORK/database-list.txt"

[ -s "$WORK/globals.sql" ] ||
    fail "Global objects dump is empty"

# Create checksums for all backup files.
(
    cd "$WORK" || exit 1
    find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' |
        LC_ALL=C sort |
        while IFS= read -r file; do
            sha256sum -- "$file"
        done
) > "$WORK/SHA256SUMS" ||
    fail "Checksum generation failed"

# Verify checksums before publishing the backup.
(
    cd "$WORK" || exit 1
    sha256sum -c SHA256SUMS
) || fail "Checksum verification failed"

# Publish daily backup atomically.
mv "$WORK" "$FINAL" || fail "Cannot publish daily backup"
trap - EXIT
log "Daily backup published: $FINAL"

# Weekly generation: Sunday only.
if [ "$DAY" != "00" ] && [ "$(date '+%u')" = "7" ]; then
    if [ ! -e "$WEEKLY/$WEEK" ]; then
        cp -al "$FINAL" "$WEEKLY/$WEEK" ||
            fail "Cannot create weekly hard-link generation"
        log "Weekly generation created: $WEEK"
    fi
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    if [ ! -e "$MONTHLY/$MONTH" ]; then
        cp -al "$FINAL" "$MONTHLY/$MONTH" ||
            fail "Cannot create monthly hard-link generation"
        log "Monthly generation created: $MONTH"
    fi
fi

prune_generations() {
    local dir="$1"
    local keep="$2"
    local remove_list

    remove_list=$(find "$dir" -mindepth 1 -maxdepth 1 -type d \
        -printf '%f\n' | LC_ALL=C sort -r | tail -n "+$((keep + 1))")

    if [ -n "$remove_list" ]; then
        while IFS= read -r name; do
            [ -n "$name" ] || continue
            case "$name" in
                *[!A-Za-z0-9_-]*)
                    fail "Unexpected generation name in $dir: $name"
                    ;;
            esac
            rm -rf -- "$dir/$name" ||
                fail "Cannot prune generation: $dir/$name"
            log "Pruned generation: $dir/$name"
        done <<< "$remove_list"
    fi
}

prune_generations "$DAILY" 7
prune_generations "$WEEKLY" 4
prune_generations "$MONTHLY" 3

log "PostgreSQL logical backup completed successfully"
SCRIPT

chmod 700 /usr/local/sbin/pg-logical-backup.sh

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"
