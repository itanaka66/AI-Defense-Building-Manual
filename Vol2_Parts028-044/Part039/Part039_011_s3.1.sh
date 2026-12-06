echo "===== VM INVENTORY ====="
qm list

echo "===== LXC INVENTORY (ID BELOW 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo "===== VZDUMP CURRENT CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi

echo "===== BACKUP STORAGE STATUS ====="
pvesm status --storage truenas-backup
