# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 5: Deciding the Schedule
# Section: 5.1 Current Jobs
# Run on: pve
# Script 1 of chapter 5 in this part

echo "===== PROXMOX BACKUP JOBS ====="
if [ -f /etc/pve/jobs.cfg ]; then
  cat /etc/pve/jobs.cfg
else
  echo "NO jobs.cfg"
fi

echo
echo "===== VZDUMP CRON ENTRIES ====="
grep -RniE 'vzdump|pg_dump|pg_dumpall' \
  /etc/cron.d /etc/cron.daily /etc/cron.weekly /etc/cron.monthly \
  /var/spool/cron/crontabs 2>/dev/null

echo
echo "===== BACKUP-RELATED SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|vzdump|postgres|dump'
