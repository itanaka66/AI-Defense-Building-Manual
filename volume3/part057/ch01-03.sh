# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 1: Checks and Copies Before the Change
# Section: 1.3 Where to Integrate, and Settings
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: AUTH INTEGRATION SOURCE INSPECTION ====="

echo
echo "--- 1. Application entry point ---"
sed -n '1,260p' app/main.py

echo
echo "--- 2. Analysis API router ---"
sed -n '1,260p' app/api/analysis.py

echo
echo "--- 3. Wazuh API router ---"
sed -n '1,320p' app/api/wazuh.py

echo
echo "--- 4. Existing package layout ---"
find app -maxdepth 3 -type f -name '*.py' -printf '%p\n' | sort

echo
echo "--- 5. Service account access to source and database ---"
namei -l app/main.py
namei -l data/ai-defense.db
id ai-defense

echo
echo "--- 6. systemd service configuration (credential values redacted) ---"
systemctl cat ai-defense-manager.service |
  sed -E \
  -e 's/(EnvironmentFile=).*/\1[REDACTED]/' \
  -e 's/(Environment=)[^ ]*(TOKEN|PASSWORD|SECRET|KEY)[^ ]*/\1[REDACTED]/Ig' \
  -e 's/(LoadCredentialEncrypted?=).*/\1[REDACTED]/'

echo
echo "--- 7. Existing API route imports and dependencies ---"
grep -RniE \
'Depends\(|Security\(|HTTPBearer|APIKey|APIRouter|include_router|FastAPI\(' \
app --include='*.py' 2>/dev/null

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_WRITTEN=NO"
echo "SERVICE_RESTARTED=NO"
