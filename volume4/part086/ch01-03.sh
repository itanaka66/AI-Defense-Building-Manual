# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.1 How Connections Currently Work
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== READINESS TESTS ====="
sed -n '1,240p' tests/test_readiness.py

echo
echo "===== API AUTHENTICATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== HEALTH AND READINESS ROUTES ====="
grep -n -A35 -B8 'health\|ready' app/main.py

echo
echo "===== CONFIGURATION TEST REFERENCES ====="
grep -R -n -E 'Settings|ollama_base_url|wazuh_relay_base_url|timeout_seconds' tests | head -70

echo
echo "===== HTTPX AND ASYNC TEST PATTERNS ====="
grep -R -n -E 'AsyncClient|MockTransport|respx|monkeypatch|AsyncMock' tests | head -90

echo
echo "===== DEPENDENCY MONITOR INSPECTION COMPLETE ====="
