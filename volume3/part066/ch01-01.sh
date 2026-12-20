# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 1: Deciding Where to Integrate
# Section: 1.1 Service Structure
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: AI DEFENSE MANAGER READ-ONLY ARCHITECTURE DISCOVERY ====="

SERVICE="ai-defense-manager.service"

echo
echo "--- 1. Service runtime properties ---"
systemctl show "$SERVICE" \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath \
  -p DropInPaths \
  -p ExecStart \
  -p NRestarts

echo
echo "--- 2. Process identity ---"
PID="$(systemctl show "$SERVICE" -p MainPID --value)"
if [ "$PID" -gt 0 ] 2>/dev/null; then
    ps -o pid,ppid,user,group,lstart,comm -p "$PID"
else
    echo "SERVICE_MAIN_PROCESS_NOT_RUNNING"
fi

echo
echo "--- 3. Listening TCP sockets ---"
ss -ltnp | grep -E '(:8000|:8765|State)' || true

echo
echo "--- 4. Relevant systemd timers ---"
systemctl list-timers --all --no-pager |
  grep -Ei 'NEXT|ai-defense|journal|fss|audit|security' || true

echo
echo "--- 5. FSS-related file metadata ---"
find /root /var/log/journal \
  -maxdepth 3 \
  -type f \
  \( -iname '*fss*' -o -iname '*journal*verify*' \) \
  -printf '%u:%g %m %s %p\n' 2>/dev/null |
  head -n 60

echo
echo "DISCOVERY_MODE=READ_ONLY"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SECRET_CONTENT_DISPLAYED=NO"
