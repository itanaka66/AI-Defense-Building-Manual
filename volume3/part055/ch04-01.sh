# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.1 Checking Before the Change
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: DOS PROTECTION IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Application entrypoint ---"
cat app/main.py

echo
echo "--- 2. Complete AI analysis service ---"
cat app/services/ai_analysis.py

echo
echo "--- 3. Systemd unit and drop-ins ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 4. Source file metadata ---"
stat -c '%n owner=%U group=%G mode=%a size=%s' \
  app/main.py \
  app/services/ai_analysis.py \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "--- 5. Python runtime ---"
./venv/bin/python --version

echo
echo "--- 6. Existing test directories ---"
find . -maxdepth 3 -type d \
  \( -name tests -o -name test \) -print

echo
echo "--- 7. Current service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "BACKUPS_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
