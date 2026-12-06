set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FULL TEST SUITE ====="
PYTHONDONTWRITEBYTECODE=1 \
PYTHONPATH=/opt/ai-defense-manager \
./venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 2. TEST FILE COUNT ====="
find tests -maxdepth 1 -type f -name 'test_*.py' | wc -l

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
