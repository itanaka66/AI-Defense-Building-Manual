echo "===== VM230: PYTHON SOURCE FILE LIST ====="

find /opt/ai-defense-manager/app \
     /opt/ai-defense-manager/tests \
     -type f -name '*.py' -print | sort

echo
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
