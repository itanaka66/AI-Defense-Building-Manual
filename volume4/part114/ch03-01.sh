# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 3: Checking the Differences from Production
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare SHA256 of the related files in production and shadow
# Changes: none (read-only; production files are also only read)

cd /var/tmp/ai-defense-manager-shadow || exit 1

for f in \
  app/main.py \
  app/services/mock_execution_adapter.py \
  app/services/dry_run_service.py \
  app/api/dry_runs.py \
  tests/test_dry_run_service.py \
  tests/test_dry_run_api.py
do
  echo "===== $f ====="
  if [ -f "/opt/ai-defense-manager/$f" ]; then
    sha256sum "/opt/ai-defense-manager/$f" "$f"
  else
    echo "PRODUCTION_FILE_ABSENT"
    sha256sum "$f"
  fi
done
