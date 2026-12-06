echo "===== LIVE HEALTH ====="
curl -sS -o /tmp/aidm-health-check.txt \
  -w 'HTTP_STATUS: %{http_code}\n' \
  http://127.0.0.1:8000/health
cat /tmp/aidm-health-check.txt
rm -f /tmp/aidm-health-check.txt

echo
echo "===== LIVE API AUTH GATES ====="
for endpoint in \
  "/api/v1/analysis" \
  "/api/v1/wazuh/events" \
  "/api/v1/wazuh/analyze"
do
  case "$endpoint" in
    "/api/v1/wazuh/events")
      method="GET"
      curl -sS -o /dev/null -w "$method $endpoint -> HTTP %{http_code}\n" \
        "http://127.0.0.1:8000$endpoint"
      ;;
    *)
      method="POST"
      curl -sS -o /dev/null -w "$method $endpoint -> HTTP %{http_code}\n" \
        -X POST -H 'Content-Type: application/json' -d '{}' \
        "http://127.0.0.1:8000$endpoint"
      ;;
  esac
done

echo
echo "===== SERVICE PID / START TIME ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecMainStartTimestamp -p ActiveState
