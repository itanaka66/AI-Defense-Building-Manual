# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 2: Investigating the Wazuh API Start Failure
# Section: 2.2 PID Files and OOM
# Run on: VM 220
# Script 3 of chapter 2 in this part

set -euo pipefail

echo "===== 1. WAZUH API PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' \
  -exec stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' {} \;

echo
echo "===== 2. API PID FILE CONTENTS (NUMERIC ONLY) ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' -print0 |
while IFS= read -r -d '' f; do
  printf 'FILE=%s ' "$f"
  if [[ "$(cat "$f" 2>/dev/null)" =~ ^[0-9]+$ ]]; then
    printf 'PID=%s\n' "$(cat "$f")"
  else
    echo "CONTENT=NON_NUMERIC_OR_EMPTY"
  fi
done

echo
echo "===== 3. RELATED PROCESS STATUS ====="
ps -eo pid,ppid,user,stat,lstart,comm,args |
  grep -E '[w]azuh-apid|[w]azuh-control|[u]vicorn' || true

echo
echo "===== 4. MANAGER LOG API REFERENCES ====="
grep -aEin 'wazuh-apid|api.*(error|fail|exception)|pid.*api' \
  /var/ossec/logs/ossec.log |
  tail -n 60 || true

echo
echo "===== 5. KERNEL OOM / PROCESS KILL RECORDS ====="
journalctl -k --since '2026-11-24 20:45:00 UTC' \
  --until '2026-11-24 21:10:00 UTC' --no-pager |
  grep -Ei 'oom|out of memory|killed process|segfault|wazuh' |
  tail -n 40 || true

echo
echo "===== PID DIAGNOSTIC COMPLETE ====="
