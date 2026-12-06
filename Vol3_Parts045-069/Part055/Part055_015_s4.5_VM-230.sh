echo "===== VM230: DOS PROTECTION POST-RESTART VERIFICATION ====="

echo
echo "--- Wait for listener (maximum 30 seconds) ---"

READY=0
for i in $(seq 1 30); do
    if ss -lnt | grep -q '127.0.0.1:8000'; then
        READY=1
        echo "LISTENER_READY=YES"
        echo "WAIT_SECONDS=$i"
        break
    fi
    sleep 1
done

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "--- Health endpoint ---"
curl --max-time 5 -sS -w '\nHTTP_STATUS=%{http_code}\n' \
    http://127.0.0.1:8000/health

echo
echo "--- Recent startup logs ---"
journalctl -u ai-defense-manager.service -n 35 --no-pager

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "LISTENER_READY=$READY"
