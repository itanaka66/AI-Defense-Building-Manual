runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -B - <<'PY'
import sys
sys.path.insert(0, "/opt/ai-defense-manager")

from app.schemas.analysis import AIAnalysisRequest

request = AIAnalysisRequest(
    events=[
        {
            "source": "wazuh",
            "severity": "high",
            "event_category": "authentication",
            "event_summary": "Repeated authentication failures",
            "source_ip": "192.0.2.10",
        }
    ]
)

print("ANALYSIS_REQUEST_OK")
print("REQUEST_ID:", request.request_id)
print("EVENT_COUNT:", len(request.events))
print("LANGUAGE:", request.requested_language)
PY
