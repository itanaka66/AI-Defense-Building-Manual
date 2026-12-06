echo "===== FAILED LXC109 BACKUP LOG ====="
grep -R -n -C 8 \
  '2026_11_23-03_00_09\|Cannot open: Permission denied\|vzdump-lxc-109' \
  /var/log/vzdump \
  /var/log/pve \
  2>/dev/null | tail -180

echo
echo "===== LXC ARCHIVE CALLER ====="
grep -n -C 10 -E '->archive\(|archive\(\$task|tmptar|target\}' \
  /usr/share/perl5/PVE/VZDump.pm \
  /usr/share/perl5/PVE/VZDump/LXC.pm 2>/dev/null | head -220

echo
echo "===== VZDUMP ARCHIVE PIPELINE ====="
grep -n -C 8 -E 'compress|tmptar|rename|target.*tmp|file.*target' \
  /usr/share/perl5/PVE/VZDump.pm | tail -220
