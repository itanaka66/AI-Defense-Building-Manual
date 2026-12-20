# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.2 Checking with a Temporary Unit
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== POST-PROBE DATABASE FILES ====="
find /opt/ai-defense-manager/data -maxdepth 1 \
  -type f -name 'ai-defense.db*' \
  -printf '%f size=%s mode=%m owner=%u:%g\n' | sort

echo
echo "===== DATABASE FILE METADATA ====="
stat -c 'size=%s mode=%a owner=%U:%G modified=%y path=%n' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== POST-PROBE CHECK COMPLETE ====="
