# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.1 /openapi.json and /ready
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SERVICE STATUS ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecMainStartTimestamp -p ActiveEnterTimestamp

echo
echo "===== LOCAL API OPENAPI REPORT SCHEMA ====="
curl -fsS --max-time 5 http://127.0.0.1:8000/openapi.json \
  | /opt/ai-defense-manager/venv/bin/python -c '
import json, sys
data = json.load(sys.stdin)
schemas = data.get("components", {}).get("schemas", {})
for name, schema in schemas.items():
    if name == "SecurityAnalysisResponse":
        props = schema.get("properties", {})
        print("SCHEMA_FOUND:", name)
        print("REPORT_FIELD_PRESENT:", "report" in props)
        print("FIELDS:", ", ".join(props.keys()))
        break
else:
    print("SCHEMA_NOT_FOUND")
'

echo
echo "===== DISK SCHEMA REPORT FIELD ====="
grep -n -E 'report: SecurityReport|def from_result' \
  app/schemas/security_analysis_response.py
