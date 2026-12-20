# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 1: VM 230's Network and Services
# Section: 1.2 The Service on Port 8000
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== PORT 8000 PROCESS ====="
PID="$(ss -lntp 2>/dev/null | sed -n 's/.*127\.0\.0\.1:8000.*pid=\([0-9]*\).*/\1/p' | head -1)"

if [ -n "$PID" ]; then
    ps -p "$PID" -o pid,ppid,user,comm,args
    echo
    echo "===== PROCESS EXECUTABLE AND WORKDIR ====="
    readlink -f "/proc/$PID/exe"
    readlink -f "/proc/$PID/cwd"
    echo
    echo "===== SYSTEMD UNIT ====="
    systemctl status "$PID" --no-pager -l 2>&1 | head -35
else
    echo "PORT_8000_PID_NOT_IDENTIFIED"
fi

echo
echo "===== RELEVANT SYSTEMD SERVICES ====="
systemctl list-units --type=service --state=running --no-legend |
    grep -Ei 'ai|defense|uvicorn|fastapi|python|gunicorn' |
    head -40

echo
echo "===== LOCAL HTTP RESPONSE ====="
for path in / /health /openapi.json; do
    echo "--- PATH=$path ---"
    curl -sS --connect-timeout 2 --max-time 5 \
        -o /dev/null \
        -w 'HTTP_STATUS=%{http_code} CONTENT_TYPE=%{content_type}\n' \
        "http://127.0.0.1:8000$path" || true
done

echo
echo "RESPONSE_BODY_DISPLAYED=NO"
echo "ENVIRONMENT_VARIABLES_DISPLAYED=NO"
