# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 4: Enabling the Timer
# Section: 4.1 Enabling
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: ENABLE PERIODIC FSS VERIFICATION TIMER ====="

echo
echo "--- 1. Enable timer ---"
systemctl enable ai-defense-fss-verify.timer
ENABLE_STATUS=$?
echo "TIMER_ENABLE_EXIT_STATUS=$ENABLE_STATUS"

if [ "$ENABLE_STATUS" -ne 0 ]; then
    exit "$ENABLE_STATUS"
fi

echo
echo "--- 2. Start timer ---"
systemctl start ai-defense-fss-verify.timer
START_STATUS=$?
echo "TIMER_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    exit "$START_STATUS"
fi

echo
echo "--- 3. Timer status ---"
systemctl status ai-defense-fss-verify.timer --no-pager

echo
echo "--- 4. Scheduled execution ---"
systemctl list-timers ai-defense-fss-verify.timer --all --no-pager

echo
echo "--- 5. Enabled and active state ---"
systemctl is-enabled ai-defense-fss-verify.timer
systemctl is-active ai-defense-fss-verify.timer

echo
echo "--- 6. Existing AI Defense Manager health ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "FSS_TIMER_ENABLED=YES"
echo "FSS_TIMER_STARTED=YES"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
