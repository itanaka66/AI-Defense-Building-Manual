# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 1: Integration Checks
# Section: 1.2 Schemas and Masking
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: EVENT SCHEMA AND SANITIZER SECURITY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- 1. Event sanitizer implementation ---"
nl -ba app/services/event_sanitizer.py

echo
echo "--- 2. SecurityEvent schema ---"
nl -ba app/schemas/security_event.py

echo
echo "--- 3. Analysis request schema ---"
nl -ba app/schemas/analysis.py

echo
echo "--- 4. Wazuh relay conversion and validation ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,190p'

echo
echo "--- 5. Analysis API response boundary ---"
nl -ba app/api/analysis.py

echo
echo "--- 6. Wazuh request schema ---"
nl -ba app/schemas/wazuh.py

echo
echo "--- 7. Existing test inventory ---"
find . -maxdepth 4 -type f \
  \( -name 'test_*.py' -o -name '*_test.py' \) \
  -not -path './venv/*' -print | sort

echo
echo "--- 8. Runtime status ---"
systemctl is-active ai-defense-manager.service
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "FILES_MODIFIED=NO"
echo "REAL_WAZUH_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
