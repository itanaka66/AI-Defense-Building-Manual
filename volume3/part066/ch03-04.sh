# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 3: Building the Verification Mechanism
# Section: 3.3 Registering and Running It Once by Hand
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== VM230: REGISTER AND MANUAL FSS VERIFICATION TEST ====="

echo
echo "--- 1. Register systemd unit definitions ---"
systemctl daemon-reload
DAEMON_RELOAD_STATUS=$?
echo "DAEMON_RELOAD_EXIT_STATUS=$DAEMON_RELOAD_STATUS"

if [ "$DAEMON_RELOAD_STATUS" -ne 0 ]; then
    echo "SYSTEMD_REGISTRATION=FAIL"
    exit "$DAEMON_RELOAD_STATUS"
fi

echo
echo "--- 2. Confirm unit definitions are recognized ---"
systemctl show ai-defense-fss-verify.service \
  -p LoadState -p FragmentPath -p User -p ProtectSystem -p ProtectHome

systemctl show ai-defense-fss-verify.timer \
  -p LoadState -p FragmentPath -p Unit -p ActiveState

echo
echo "--- 3. Run verification service once ---"
systemctl start ai-defense-fss-verify.service
SERVICE_START_STATUS=$?
echo "SERVICE_START_COMMAND_EXIT_STATUS=$SERVICE_START_STATUS"

echo
echo "--- 4. Service execution result ---"
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus

echo
echo "--- 5. Verification journal output ---"
journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat -n 100

echo
echo "--- 6. Confirm timer remains disabled and inactive ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true

echo
echo "TIMER_ENABLE_REQUESTED=NO"
echo "TIMER_START_REQUESTED=NO"
echo "AI_DEFENSE_MANAGER_RESTARTED=NO"
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
