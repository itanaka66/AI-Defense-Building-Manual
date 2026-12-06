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
