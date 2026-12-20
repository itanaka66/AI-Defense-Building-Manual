# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 42 — Chapter 4: Checks Before the First Run
# Section: 4.2 Timer, Job and Mount
# Run on: pve
# Script 3 of chapter 4 in this part

echo "===== VERIFY LXC 109 BACKUP JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json |
jq '{
  id: .id,
  enabled: .enabled,
  schedule: .schedule,
  storage: .storage,
  vmid: .vmid,
  mode: .mode,
  compress: .compress,
  retention: .["prune-backups"],
  repeat_missed: .["repeat-missed"]
}'
