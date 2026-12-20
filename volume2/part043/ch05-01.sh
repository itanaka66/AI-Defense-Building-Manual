# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 5: Making the Job's Temporary Directory Local
# Section: 5.2 Setting It
# Run on: pve
# Script 1 of chapter 5 in this part

echo "===== BACKUP CURRENT JOB CONFIGURATION ====="
BACKUP_DIR="/root/lxc109-job-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

if cp -a /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"; then
    sha256sum /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"
    echo "CONFIG_BACKUP=$BACKUP_DIR/jobs.cfg"
else
    echo "ERROR: Configuration backup failed. No changes made."
fi

if [ -f "$BACKUP_DIR/jobs.cfg" ]; then
    echo
    echo "===== APPLY TMPDIR TO LXC109 JOB ONLY ====="
    pvesh set /cluster/backup/lxc109-daily --tmpdir /var/tmp
    UPDATE_EXIT=$?
    echo "UPDATE_EXIT=$UPDATE_EXIT"

    if [ "$UPDATE_EXIT" -eq 0 ]; then
        echo
        echo "===== VERIFY JOB THROUGH API ====="
        pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

        echo
        echo "===== VERIFY PERSISTED JOB CONFIG ====="
        grep -A 16 '^vzdump: lxc109-daily' /etc/pve/jobs.cfg
    fi
fi
