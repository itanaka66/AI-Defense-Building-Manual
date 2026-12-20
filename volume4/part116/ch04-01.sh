# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 4: Differences Between Production and the Shadow
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the execution-related file layout of production and shadow
# Changes: none (read-only)

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

for f in \
  app/services/execution_gateway.py \
  app/services/mock_execution_adapter.py \
  app/services/dry_run_service.py \
  app/services/execution_verification.py \
  app/api/executions.py \
  app/api/dry_runs.py \
  app/api/execution_verifications.py \
  tests/test_execution_gateway.py \
  tests/test_mock_execution_adapter.py \
  tests/test_dry_run_service.py \
  tests/test_execution_verification_service.py \
  tests/test_execution_api.py \
  tests/test_dry_run_api.py \
  tests/test_execution_verification_api.py
do
  printf '\n%s\n' "$f"
  [ -f "$PROD/$f" ] && echo "  PRODUCTION: EXISTS" || echo "  PRODUCTION: MISSING"
  [ -f "$SHADOW/$f" ] && echo "  SHADOW:     EXISTS" || echo "  SHADOW:     MISSING"
done
