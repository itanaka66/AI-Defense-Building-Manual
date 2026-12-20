# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 3: Access Control and DoS Checks
# Section: 3.1 Access Control
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API ACCESS CONTROL AUDIT ====="

echo
echo "--- 1. Application entrypoint and middleware ---"
nl -ba app/main.py

echo
echo "--- 2. Authentication and authorization references ---"
grep -RInE \
  'HTTPBearer|OAuth2|APIKey|HTTPBasic|Depends\(|Security\(|middleware|authentication|authorization|CORS|CORSMiddleware' \
  app --include='*.py' || true

echo
echo "--- 3. All API route declarations ---"
grep -RInE \
  '@router\.(get|post|put|patch|delete)|APIRouter\(' \
  app/api --include='*.py'

echo
echo "--- 4. Runtime configuration definitions ---"
nl -ba app/core/config.py

echo
echo "--- 5. Service bind and execution settings ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p EnvironmentFiles \
  -p NoNewPrivileges -p ProtectSystem \
  -p RestrictAddressFamilies -p ReadWritePaths

echo
echo "--- 6. Listener verification ---"
ss -lntp | grep ':8000' || true

echo
echo "--- 7. Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
