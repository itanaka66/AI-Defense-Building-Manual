echo "===== PRE-BACKUP SAFETY CHECK ====="

if ! mountpoint -q /mnt/pve/backup; then
    echo "ERROR: TrueNAS backup mount is not mounted. Backup skipped."
else
    findmnt -T /mnt/pve/backup
    pvesm status --storage truenas-backup

    if pgrep -x vzdump >/dev/null 2>&1; then
        echo "ERROR: Another vzdump process is running. Backup skipped."
    else
        echo
        echo "===== START LXC109 BACKUP ====="
        START_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
        START_EPOCH="$(date +%s)"

        vzdump 109 \
          --storage truenas-backup \
          --mode snapshot \
          --compress zstd \
          --tmpdir /var/tmp

        BACKUP_EXIT=$?
        echo "BACKUP_EXIT=$BACKUP_EXIT"

        echo
        echo "===== NEW ARCHIVE CHECK ====="
        ARCHIVE="$(find /mnt/pve/backup/dump \
          -maxdepth 1 -type f \
          -name 'vzdump-lxc-109-*.tar.zst' \
          -newermt "@$START_EPOCH" \
          -printf '%T@ %p\n' 2>/dev/null |
          sort -nr | head -1 | cut -d' ' -f2-)"

        if [ -n "$ARCHIVE" ]; then
            echo "ARCHIVE=$ARCHIVE"
            ls -lh "$ARCHIVE"

            echo
            echo "===== ZSTD INTEGRITY TEST ====="
            zstd -t "$ARCHIVE"
            echo "ZSTD_TEST_EXIT=$?"
        else
            echo "No new LXC109 archive found."
        fi

        echo
        echo "===== BACKUP LOGS ====="
        find /var/log/vzdump -maxdepth 1 -type f \
          -newermt "@$START_EPOCH" -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' \
          2>/dev/null | sort
    fi
fi
