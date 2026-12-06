echo "===== TMPDIR PARAMETER DEFINITION ====="
sed -n '225,265p' /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== VZDUMP JOB API SCHEMA ====="
grep -R -n -C 5 -E 'tmpdir|job.*param|prune-backups|schedule' \
  /usr/share/perl5/PVE/API2/VZDump.pm \
  /usr/share/perl5/PVE/Jobs \
  2>/dev/null | head -240

echo
echo "===== LOCAL TMP DIRECTORY ====="
stat -c '%A %a %U:%G %n' /var/tmp
findmnt -T /var/tmp
df -h /var/tmp
