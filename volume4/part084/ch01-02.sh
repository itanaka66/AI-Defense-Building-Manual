# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 1: Checking the DB Migration and Backups
# Section: 1.2 Migration and Backups
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPLETE EXECUTION MIGRATION ====="
sed -n '1,125p' app/services/execution_gateway.py

echo
echo "===== 2. MIGRATION TEST COVERAGE ====="
grep -nE -C 4 \
  'migrat|foreign_key|rollback|preserv|execution_records_new|initialize_database|user_version' \
  tests/test_execution_gateway.py tests/test_execution_timeout_monitor.py

echo
echo "===== 3. BACKUP-RELATED SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager | grep -Ei 'NEXT|backup|sqlite|defense|fs'

echo
echo "===== 4. BACKUP-RELATED SYSTEMD SERVICES ====="
systemctl list-unit-files --type=service --no-pager | grep -Ei 'backup|sqlite|defense|fs'

echo
echo "===== 5. BACKUP SCRIPT CANDIDATES ====="
find /etc/systemd/system /usr/local/sbin /usr/local/bin /opt/ai-defense-manager \
  -maxdepth 3 -type f \
  \( -iname '*backup*' -o -iname '*sqlite*' \) \
  -print 2>/dev/null | sort

echo
echo "===== 6. DATABASE INITIALIZATION CALL SITES ====="
grep -R -n \
  'initialize_database()' \
  app tests 2>/dev/null | head -100

echo
echo "===== 7. READ-ONLY INSPECTION COMPLETE ====="
