# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.1 Checking Before the Change
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: DOS PATCH FINAL PRECHECK ====="

echo
echo "--- 1. Existing test files ---"
find tests -maxdepth 3 -type f -printf '%p\n' | sort

echo
echo "--- 2. Existing test configuration ---"
find . -maxdepth 2 -type f \
  \( -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'tox.ini' -o -name 'conftest.py' \) \
  -print

echo
echo "--- 3. Full systemd ExecStart ---"
systemctl show ai-defense-manager.service -p ExecStart --value

echo
echo "--- 4. Existing drop-in files ---"
find /etc/systemd/system/ai-defense-manager.service.d \
  -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | sort

echo
echo "--- 5. Current source hashes ---"
sha256sum app/main.py app/services/ai_analysis.py

echo
echo "--- 6. Current service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "FILES_MODIFIED=NO"
echo "BACKUPS_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
