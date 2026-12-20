# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 3: Finding and Deleting the Leftover PID Files
# Section: 3.1 Matching PID Files Against Processes
# Run on: VM 220
# Script 1 of chapter 3 in this part

set -u

echo "===== 1. ADDITIONAL DAEMON LIST ====="
if [ -r /var/ossec/bin/.process_list ]; then
  grep -nE 'CDAEMONS|DAEMONS|wazuh-' /var/ossec/bin/.process_list |
    sed -E 's/(TOKEN|PASSWORD|SECRET|KEY)[^=]*=.*/\1=[REDACTED]/I' |
    head -n 100
else
  echo "PROCESS_LIST_NOT_FOUND"
fi

echo
echo "===== 2. PID FILE TO PROCESS MATCH ====="
for f in /var/ossec/var/run/wazuh-*.pid; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  pid=$(cat "$f" 2>/dev/null || true)

  if [[ "$pid" =~ ^[0-9]+$ ]]; then
    if [ -d "/proc/$pid" ]; then
      comm=$(cat "/proc/$pid/comm" 2>/dev/null || echo UNKNOWN)
      state=$(awk '/^State:/ {print $2}' "/proc/$pid/status" 2>/dev/null || echo UNKNOWN)
      cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null |
        cut -c1-180)
      printf '%s | PID=%s | EXISTS | COMM=%s | STATE=%s | CMD=%s\n' \
        "$name" "$pid" "$comm" "$state" "$cmd"
    else
      printf '%s | PID=%s | PROCESS_ABSENT\n' "$name" "$pid"
    fi
  else
    printf '%s | EMPTY_OR_INVALID_PID_FILE\n' "$name"
  fi
done

echo
echo "===== 3. API CHILD PROCESS FILES ====="
for f in /var/ossec/var/run/wazuh-apid*.pid; do
  [ -f "$f" ] || continue
  stat -c '%n | size=%s | owner=%U:%G | mode=%a' "$f"
done

echo
echo "===== 4. PID FILE INSPECTION COMPLETE ====="
