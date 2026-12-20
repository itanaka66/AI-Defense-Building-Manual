# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.1 What Is Failing
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== 1. FSS SCRIPT METADATA ====="
stat -c '%A %U:%G %s bytes %n' /usr/local/sbin/ai-defense-fss-verify
file /usr/local/sbin/ai-defense-fss-verify

echo
echo "===== 2. FSS SCRIPT CONTENT (SENSITIVE LINES REDACTED) ====="
awk '
  BEGIN { IGNORECASE=1 }
  /secret|token|password|private.?key|BEGIN.*KEY/ {
    print NR ": [REDACTED]"
    next
  }
  { print NR ": " $0 }
' /usr/local/sbin/ai-defense-fss-verify | head -240

echo
echo "===== 3. FSS SERVICE RECENT LOG ====="
journalctl -u ai-defense-fss-verify.service \
  -n 40 --no-pager -o short-iso

echo
echo "===== 4. FSS TIMER STATE ====="
systemctl show ai-defense-fss-verify.timer \
  -p ActiveState -p SubState -p UnitFileState \
  -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== 5. FSS AUDIT COMPLETE ====="
