# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 2: APIs, Storage and Exposure
# Section: 2.3 External Exposure and DB Permissions
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: API EXPOSURE AND DATABASE PERMISSION AUDIT ====="

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- AI Defense Manager process ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group

PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"

if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    echo
    echo "--- Process identity ---"
    ps -p "$PID" -o pid,ppid,user,group,stat,comm
fi

echo
echo "--- Database file metadata only ---"
if [ -e /opt/ai-defense-manager/data/ai-defense.db ]; then
    stat -c 'type=%F owner=%U:%G mode=%a size=%s' \
      /opt/ai-defense-manager/data/ai-defense.db
else
    echo "DATABASE_FILE=NOT_FOUND"
fi

if [ -d /opt/ai-defense-manager/data ]; then
    stat -c 'directory_owner=%U:%G directory_mode=%a' \
      /opt/ai-defense-manager/data
fi

echo
echo "DATABASE_CONTENT_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
