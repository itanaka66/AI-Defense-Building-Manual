# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 64 — Chapter 1: Restarting journald
# Section: 1.1 Restart and Sealing State
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: RESTART JOURNALD AND CHECK FSS SEALING ====="

echo
echo "--- 1. Restart systemd-journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_EXIT_STATUS=$RESTART_STATUS"

if [ "$RESTART_STATUS" -ne 0 ]; then
    echo "JOURNALD_RESTART=FAIL"
    exit "$RESTART_STATUS"
fi

echo
echo "--- 2. Service runtime status ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts \
  -p ExecMainStartTimestamp

echo
echo "--- 3. Journal files and FSS tag counts ---"
find /var/log/journal -type f -name '*.journal' -print0 |
while IFS= read -r -d '' f; do
    echo
    echo "FILE=$(basename "$f")"
    journalctl --header --file="$f" 2>/dev/null |
      grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):' ||
      true
done

echo
echo "--- 4. Recent journald messages ---"
journalctl -u systemd-journald.service -n 12 --no-pager

echo
echo "JOURNALD_RESTARTED=YES"
echo "FSS_TAG_VERIFICATION=NOT_YET_CONFIRMED"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
