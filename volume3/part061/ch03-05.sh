# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 3: Setting the Size Limit
# Section: 3.5 Integrity After the Restart
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== VM230: POST-RESTART JOURNAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Journal file integrity verification ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "JOURNAL_FILES_PASS=" pass
      print "JOURNAL_FILES_FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
      if (fail > 0) print "INTEGRITY_RESULT=FAIL"
      else if (pass > 0) print "INTEGRITY_RESULT=PASS"
      else print "INTEGRITY_RESULT=UNKNOWN"
    }
  '

echo
echo "--- 2. Journald errors since restart ---"
for priority in err warning; do
  count=$(journalctl --since "2026-11-23 23:15:09 UTC" \
    -u systemd-journald.service \
    -p "$priority" --no-pager -o cat 2>/dev/null | wc -l)
  echo "JOURNALD_${priority^^}_COUNT=$count"
done

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 4. AI Defense Manager service state ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 5. Local health endpoint ---"
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
