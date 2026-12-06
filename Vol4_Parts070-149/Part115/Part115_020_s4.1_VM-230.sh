# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the shadow API process state and startup settings
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

echo "===== PROCESS ====="
ps -p 21984 -o pid,ppid,user,stat,etime,args

echo "===== STARTUP REFERENCES ====="
grep -R -nE 'uvicorn.*8001|127\.0\.0\.1:8001' \
  README* docs scripts 2>/dev/null | head -30

echo "===== LOG FILE ====="
stat data/uvicorn.log
