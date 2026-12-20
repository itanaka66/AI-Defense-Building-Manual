# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 4: Making the Script Safer
# Section: 4.2 Replacing It
# Run on: pve
# Script 1 of chapter 4 in this part

SCRIPT="/usr/local/sbin/pg-logical-backup.sh"
NEW="/root/pg-logical-backup.sh.new"
BACKUP="/root/pg-logical-backup.sh.before-safety-fix-20261122"

echo "===== 1. PRESERVE CURRENT SCRIPT ====="
if [ -e "$BACKUP" ]; then
  echo "ABORT: backup copy already exists: $BACKUP"
else
  cp -a "$SCRIPT" "$BACKUP"
  echo "SCRIPT_BACKUP_EXIT=$?"
fi

if [ -f "$BACKUP" ]; then
  cat > "$NEW" <<'SCRIPT_EOF'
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

verify_backup_dir() {
    local dir="$1"

    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        return 1
    [ -f "$dir/SHA256SUMS" ] && [ ! -L "$dir/SHA256SUMS" ] ||
        return 1

    (
        cd "$dir" &&
        sha256sum --status -c SHA256SUMS
    )
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fqx '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    [ -d "$dir" ] && [ ! -L "$dir" ] ||
        fail "Backup directory is not a real directory: $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK=""
ACTIVE_TMP=""

cleanup() {
    if [ -n "$WORK" ] &&
       [[ "$WORK" == "$STAGING/"* ]] &&
       [ -d "$WORK" ] && [ ! -L "$WORK" ]; then
        rm -rf -- "$WORK"
    fi

    if [ -n "$ACTIVE_TMP" ] &&
       { [[ "$ACTIVE_TMP" == "$WEEKLY/"* ]] ||
         [[ "$ACTIVE_TMP" == "$MONTHLY/"* ]]; } &&
       [ -d "$ACTIVE_TMP" ] && [ ! -L "$ACTIVE_TMP" ]; then
        rm -rf -- "$ACTIVE_TMP"
    fi
}
trap cleanup EXIT

# Reuse an existing daily generation only after checksum verification.
if [ -e "$FINAL" ]; then
    verify_backup_dir "$FINAL" ||
        fail "Existing daily backup failed verification: $FINAL"
    log "Existing daily backup verified; reusing: $FINAL"
else
    WORK="$STAGING/${DATE}-$$"
    mkdir -m 700 "$WORK" ||
        fail "Cannot create staging directory"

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

    # Save extension inventory and database dumps.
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

    verify_backup_dir "$WORK" ||
        fail "Staging checksum verification failed"

    # Publish daily backup atomically.
    [ ! -e "$FINAL" ] ||
        fail "Daily backup appeared during this run: $FINAL"

    mv -T -- "$WORK" "$FINAL" ||
        fail "Cannot publish daily backup"

    WORK=""
    log "Daily backup published: $FINAL"
fi

# Create a verified hard-link generation and publish it atomically.
create_generation() {
    local source="$1"
    local parent="$2"
    local name="$3"
    local target="$parent/$name"
    local tmp="$parent/.${name}.tmp.$$"

    case "$parent:$name" in
        "$WEEKLY":????-W??|"$MONTHLY":????-??)
            ;;
        *)
            fail "Invalid generation target: $target"
            ;;
    esac

    if [ -e "$target" ]; then
        verify_backup_dir "$target" ||
            fail "Existing generation failed verification: $target"
        log "Existing generation verified: $target"
        return 0
    fi

    [ ! -e "$tmp" ] ||
        fail "Temporary generation already exists: $tmp"

    ACTIVE_TMP="$tmp"

    cp -al -- "$source" "$tmp" ||
        fail "Cannot create temporary hard-link generation: $tmp"

    verify_backup_dir "$tmp" ||
        fail "Temporary generation failed verification: $tmp"

    [ ! -e "$target" ] ||
        fail "Generation target appeared during creation: $target"

    mv -T -- "$tmp" "$target" ||
        fail "Cannot publish generation: $target"

    ACTIVE_TMP=""
    log "Generation published: $target"
}

# Weekly generation: Sunday only.
if [ "$(date '+%u')" = "7" ]; then
    create_generation "$FINAL" "$WEEKLY" "$WEEK"
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    create_generation "$FINAL" "$MONTHLY" "$MONTH"
fi

# Prune only validated generation directories.
prune_generations() {
    local dir="$1"
    local kind="$2"
    local keep="$3"
    local name
    local target
    local -a generations=()

    mapfile -t generations < <(
        find "$dir" -mindepth 1 -maxdepth 1 -type d \
            -printf '%f\n' | LC_ALL=C sort -r
    )

    for name in "${generations[@]}"; do
        case "$kind:$name" in
            daily:????-??-??|weekly:????-W??|monthly:????-??)
                ;;
            *)
                fail "Unexpected generation name in $dir: $name"
                ;;
        esac
    done

    if [ "${#generations[@]}" -gt "$keep" ]; then
        for name in "${generations[@]:$keep}"; do
            target="$dir/$name"

            [ -d "$target" ] && [ ! -L "$target" ] ||
                fail "Prune target is not a real directory: $target"

            rm -rf -- "$target" ||
                fail "Cannot prune generation: $target"

            log "Pruned generation: $target"
        done
    fi
}

prune_generations "$DAILY" daily 7
prune_generations "$WEEKLY" weekly 4
prune_generations "$MONTHLY" monthly 3

log "PostgreSQL logical backup completed successfully"
SCRIPT_EOF

  echo
  echo "===== 2. CHECK NEW SCRIPT SYNTAX ====="
  bash -n "$NEW"
  SYNTAX_EXIT=$?
  echo "BASH_SYNTAX_EXIT=$SYNTAX_EXIT"

  if [ "$SYNTAX_EXIT" -eq 0 ]; then
    echo
    echo "===== 3. INSTALL NEW SCRIPT ====="
    install -o root -g root -m 700 "$NEW" "$SCRIPT"
    INSTALL_EXIT=$?
    echo "INSTALL_EXIT=$INSTALL_EXIT"

    if [ "$INSTALL_EXIT" -eq 0 ]; then
      rm -f -- "$NEW"
      echo
      echo "===== 4. VERIFY INSTALLED SCRIPT ====="
      stat -c '%A %U:%G %n' "$SCRIPT"
      bash -n "$SCRIPT"
      echo "INSTALLED_SYNTAX_EXIT=$?"
    fi
  fi
else
  echo "ABORT: original script backup was not created"
fi

echo
echo "===== TIMER STATE (MUST REMAIN DISABLED) ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
