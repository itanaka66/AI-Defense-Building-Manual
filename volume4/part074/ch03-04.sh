# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 3: Finding and Deleting the Leftover PID Files
# Section: 3.3 Checking Again
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== STALE PID REVALIDATION ====="

for f in \
  /var/ossec/var/run/wazuh-apid_auth-1588.pid \
  /var/ossec/var/run/wazuh-apid_auth-1589.pid \
  /var/ossec/var/run/wazuh-apid_events-1595.pid \
  /var/ossec/var/run/wazuh-apid_exec-1592.pid \
  /var/ossec/var/run/wazuh-authd-1633.pid \
  /var/ossec/var/run/wazuh-db-1649.pid \
  /var/ossec/var/run/wazuh-db-1665.pid
do
  [ -f "$f" ] || continue

  pid=$(cat "$f" 2>/dev/null)

  if ! [[ "$pid" =~ ^[0-9]+$ ]]; then
    echo "$(basename "$f"): EMPTY_OR_INVALID"
  elif [ -d "/proc/$pid" ]; then
    echo "$(basename "$f"): PID_EXISTS"
    ps -p "$pid" -o pid=,ppid=,stat=,comm=
  else
    echo "$(basename "$f"): PROCESS_ABSENT"
  fi
done

echo "===== REVALIDATION COMPLETE ====="
