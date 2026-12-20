# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.1 Service and Application
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -uo pipefail

echo "===== VM230: AI DEFENSE AGENT BUILD PREFLIGHT ====="

echo
echo "--- 1. Host and account ---"
hostname
id

echo
echo "--- 2. Existing service state ---"
systemctl status ai-defense-manager.service --no-pager -l | head -35

echo
echo "--- 3. Service configuration metadata ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p User \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- 4. Running application process ---"
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
if [ "${PID:-0}" -gt 0 ] 2>/dev/null; then
  ps -p "$PID" -o pid=,user=,stat=,etime=,comm=
  printf 'PROCESS_CWD='
  readlink "/proc/$PID/cwd" || true
else
  echo "MAINPID_NOT_AVAILABLE"
fi

echo
echo "--- 5. Existing application directory candidates ---"
for d in /opt/ai-defense-manager /opt/ai-defense /home/aidefense/ai-defense-manager; do
  if [ -d "$d" ]; then
    ls -ld "$d"
    find "$d" -maxdepth 2 -type d \
      \( -name agents -o -name api -o -name core -o -name policies -o -name schemas -o -name services \) \
      -print 2>/dev/null
  fi
done

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "SERVICE_RESTARTED=NO"
echo "FILES_MODIFIED=NO"
