# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 3: Building the Verification Mechanism
# Section: 3.2 Static Checks
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: FSS VERIFIER STATIC SECURITY AUDIT ====="

SCRIPT="/usr/local/sbin/ai-defense-fss-verify"
SERVICE="/etc/systemd/system/ai-defense-fss-verify.service"
TIMER="/etc/systemd/system/ai-defense-fss-verify.timer"

echo
echo "--- 1. Verification script source ---"
nl -ba "$SCRIPT"

echo
echo "--- 2. Shell syntax validation ---"
bash -n "$SCRIPT"
echo "SCRIPT_SYNTAX_STATUS=$?"

echo
echo "--- 3. systemd unit syntax validation ---"
systemd-analyze verify "$SERVICE" "$TIMER"
echo "SYSTEMD_UNIT_VERIFY_STATUS=$?"

echo
echo "--- 4. File ownership and permissions ---"
stat -c '%A %a %U:%G %n' "$SCRIPT" "$SERVICE" "$TIMER" \
  /root/fss-verification-key-20261124.txt \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169

echo
echo "--- 5. Timer and service runtime state ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.service 2>&1 || true

echo
echo "STATIC_AUDIT_ONLY=YES"
echo "VERIFICATION_SCRIPT_EXECUTED=NO"
echo "SYSTEMD_DAEMON_RELOAD=NO"
echo "FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
