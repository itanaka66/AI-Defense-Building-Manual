# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 3: Checking over HTTP
# Section: 3.2 AI Analysis
# Run on: VM 230
# Script 2 of chapter 3 in this part

curl --fail --silent --show-error --max-time 180 \
  -X POST 'http://127.0.0.1:8000/api/v1/wazuh/analyze' \
  -H 'Content-Type: application/json' \
  -d '{
    "limit": 5,
    "since_minutes": 60,
    "analysis_context": "Analyze the recent Wazuh security events. Only propose defensive operations; do not execute them.",
    "requested_language": "ja"
  }' \
  | ./venv/bin/python -c 'import json,sys; d=json.load(sys.stdin); print("severity:",d.get("severity")); print("confidence:",d.get("confidence")); print("recommended_action:",d.get("recommended_action")); print("requires_human_approval:",d.get("requires_human_approval")); print("evidence_event_count:",len(d.get("evidence_event_ids",[]))); print("target_ip:",d.get("target_ip")); print("ttl_seconds:",d.get("ttl_seconds")); print("summary:",d.get("summary")); print("reasoning:",d.get("reasoning")); print("WAZUH_HTTP_AI_ANALYSIS_OK")'
