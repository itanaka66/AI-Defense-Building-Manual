# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 3: Fixing the Address the Relay Allows
# Section: 3.2 How It Is Used
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== VM220: RELAY CLIENT IP AUTHORIZATION AUDIT ====="

cd /opt/ai-defense-relay || true

echo
echo "--- ALLOWED_CLIENT definition and references ---"
grep -n -C 8 'ALLOWED_CLIENT' relay.py

echo
echo "--- Request client address handling ---"
grep -n -C 5 -E 'client\.host|remote_addr|X-Forwarded-For|request\.client' relay.py

echo
echo "--- Source metadata and current hash ---"
stat -c 'owner=%U:%G mode=%a size=%s' relay.py
sha256sum relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
