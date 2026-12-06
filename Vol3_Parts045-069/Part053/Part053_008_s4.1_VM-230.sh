echo "===== VM230: LLM OUTPUT AND DATA FLOW SAFETY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- AI analysis service ---"
nl -ba app/services/ai_analysis.py | sed -n '1,300p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,240p'

echo
echo "--- Analysis request schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,220p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,220p'

echo
echo "--- Sanitizer call sites ---"
grep -RInE 'sanitize_event_summary|sanitize.*summary|sanitize.*reasoning|sanitize.*proposal' \
  app --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
