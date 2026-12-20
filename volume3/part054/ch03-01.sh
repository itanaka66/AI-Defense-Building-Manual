# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 3: Masking the Wazuh Event Retrieval API Too
# Section: 3.1 Checking the API Return Values
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== VM230: API RESPONSE BOUNDARY STATIC AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Analysis API routes ---"
for f in app/api/analysis.py app/api/wazuh.py; do
    if [ -f "$f" ]; then
        echo
        echo "### $f"
        nl -ba "$f" | sed -n '1,300p'
    fi
done

echo
echo "--- Response and request schemas ---"
for f in \
    app/schemas/analysis.py \
    app/schemas/analysis_proposal.py \
    app/schemas/security_event.py \
    app/schemas/wazuh.py
do
    if [ -f "$f" ]; then
        echo
        echo "### $f"
        nl -ba "$f" | sed -n '1,260p'
    fi
done

echo
echo "--- Router registration and exception handling ---"
grep -RInE \
    'include_router|exception_handler|HTTPException|response_model|return proposal|return .*analysis|save_analysis' \
    app/main.py app/api app/core \
    --include='*.py' 2>/dev/null | head -240

echo
echo "--- API response boundary audit complete ---"
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "LIVE_WAZUH_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
