# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 6: Registering the LXC 109 Job While Disabled
# Run on: pve
# Script 1 of chapter 6 in this part

pvesh create /cluster/backup \
  --id lxc109-daily \
  --node pve \
  --vmid 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd \
  --prune-backups 'keep-daily=7,keep-weekly=4,keep-monthly=3' \
  --schedule '*-*-* 03:00:00' \
  --enabled 0 \
  --repeat-missed 0 \
  --comment 'LXC 109 daily snapshot backup to TrueNAS'
