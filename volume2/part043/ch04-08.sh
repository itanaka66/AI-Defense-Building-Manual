# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 4: Why the LXC 109 Backup Failed
# Section: 4.5 Can the Temporary Directory Be Set per Job?
# Run on: pve
# Script 8 of chapter 4 in this part

echo "===== BACKUP JOB UPDATE API ====="
sed -n '344,475p' /usr/share/perl5/PVE/API2/Backup.pm

echo
echo "===== JOB CONFIG PROPERTY INHERITANCE ====="
grep -n -A 45 -B 8 'sub json_config_properties' \
  /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo
echo "===== CURRENT JOB DETAILS ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty
