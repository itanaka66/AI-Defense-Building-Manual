# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.3 Capacity and the Backup to Use
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== FILESYSTEM CAPACITY ====="
df -h /opt /var/tmp

echo
echo "===== PROJECT SIZE (EXCLUDING VENV/CACHE) ====="
du -sh \
  app tests config logs \
  requirements.lock 2>/dev/null

echo
echo "===== VENV SIZE ====="
du -sh venv 2>/dev/null

echo
echo "===== PROJECT TOP-LEVEL PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager \
  /opt/ai-defense-manager/app \
  /opt/ai-defense-manager/tests \
  /opt/ai-defense-manager/config \
  /opt/ai-defense-manager/venv \
  /opt/ai-defense-manager/data

echo
echo "===== SERVICE USER WRITE ACCESS ====="
for path in /opt/ai-defense-manager /var/tmp /opt/ai-defense-manager/logs; do
  if runuser -u ai-defense -- test -w "$path"; then
    echo "WRITABLE: $path"
  else
    echo "NOT_WRITABLE: $path"
  fi
done

echo
echo "===== SOURCE FILE COUNT ====="
find app -type f -name '*.py' | wc -l
