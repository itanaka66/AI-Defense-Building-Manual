echo "===== BOOT HISTORY ====="
journalctl --list-boots --no-pager

echo
echo "===== WTMP REBOOT / SHUTDOWN HISTORY ====="
if command -v last >/dev/null 2>&1; then
  last -x -F -n 40
else
  echo "last command unavailable"
fi

echo
echo "===== BOOT HISTORY REVIEW COMPLETE ====="
