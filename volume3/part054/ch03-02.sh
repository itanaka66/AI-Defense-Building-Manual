# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 3: Masking the Wazuh Event Retrieval API Too
# Section: 3.2 The Conversion in the Retrieval API
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230: WAZUH EVENT RESPONSE SANITIZATION AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh relay conversion ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,280p'

echo
echo "--- Event sanitizer implementation ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,240p'

echo
echo "--- Sanitizer usage across application ---"
grep -RInE \
    'sanitize_event_summary|event_summary\s*=|event_summary=' \
    app --include='*.py' 2>/dev/null

echo
echo "--- Wazuh event endpoint response path ---"
grep -RInE \
    'fetch_wazuh_events|@router.get\("/events"|response_model=list\[SecurityEvent\]' \
    app --include='*.py' 2>/dev/null

echo
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
