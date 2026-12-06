cd /opt/ai-defense-manager || exit 1

echo "===== NOTIFICATION / ALERT IMPLEMENTATION SEARCH ====="
grep -RInE \
  'notification|notify|webhook|slack|alert|incident|email|smtp|telegram' \
  app tests \
  --include='*.py' \
  | head -100

echo
echo "===== EXISTING ROUTERS AND SERVICES ====="
find app -maxdepth 3 -type f \
  \( -path '*/api/*' -o -path '*/services/*' \) \
  -name '*.py' -printf '%p\n' | sort

echo
echo "===== SYSTEMD MONITOR UNITS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'dependency|timeout|fss|ai-defense'
