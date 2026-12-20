# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 115 — Chapter 4: The State of the Shadow API
# Section: 4.1 The Process
# Run on: VM 230
# Script 2 of chapter 4 in this part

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
