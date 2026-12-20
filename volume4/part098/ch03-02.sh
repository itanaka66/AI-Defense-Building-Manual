# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 3: Auditing the Differences Between Production and Shadow
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -e

echo "===== ANALYSIS HISTORY SOURCE DIFF ====="
diff -u \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py || true

echo
echo "===== DATABASE PATH REFERENCES ====="
grep -n -E 'DB_PATH|ai-defense\.db|shadow' \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py

echo
echo "===== PRODUCTION SOURCE HASH ====="
sha256sum /opt/ai-defense-manager/app/services/analysis_history.py

echo
echo "===== SHADOW SOURCE HASH ====="
sha256sum /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
