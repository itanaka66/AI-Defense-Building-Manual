set -e

PID=724

echo "===== COMMAND LINE ====="
tr '\0' ' ' < "/proc/$PID/cmdline"
echo

echo
echo "===== WORKING DIRECTORY ====="
readlink -f "/proc/$PID/cwd"

echo
echo "===== EXECUTABLE ====="
readlink -f "/proc/$PID/exe"

echo
echo "===== PYTHON ENVIRONMENT (SAFE FIELDS ONLY) ====="
tr '\0' '\n' < "/proc/$PID/environ" |
  grep -E '^(VIRTUAL_ENV|PYTHONPATH|PYTHONHOME|PWD)=' || true

echo
echo "===== SHADOW PROCESS ====="
if test -f /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid; then
  SPID=$(cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid)
  ps -p "$SPID" -o pid,user,lstart,etime,args
else
  echo "SHADOW_PID_FILE_MISSING"
fi
