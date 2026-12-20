# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 258 — Chapter 3: Restarting the API
# Run on: VM 230
# Script 6 of chapter 3 in this part

systemctl is-active ai-defense-manager.service && systemctl show ai-defense-manager.service -p NRestarts -p MainPID --no-pager && curl --max-time 5 -sS -o /dev/null -w 'HTTP %{http_code}\n' http://127.0.0.1:8000/openapi.json
