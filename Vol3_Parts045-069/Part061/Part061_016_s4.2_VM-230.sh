echo "===== VM230: JOURNAL GLOBAL TIME RANGE VERIFICATION ====="

echo
echo "--- 1. Earliest journal timestamp ---"
journalctl --no-pager -o short-iso |
  head -1

echo
echo "--- 2. Latest journal timestamp ---"
journalctl --no-pager -o short-iso |
  tail -1

echo
echo "--- 3. Boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Journal file verification summary ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "PASS=" pass
      print "FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
    }
  '

echo
echo "--- 5. Current journald state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
