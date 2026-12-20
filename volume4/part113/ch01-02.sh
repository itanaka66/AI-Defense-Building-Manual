# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 113 — Chapter 1: Building the Service
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the syntax and import of the shadow dry-run service
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dry_run_service.py &&
/opt/ai-defense-manager/venv/bin/python -c \
  "from app.services.dry_run_service import simulate_approved_proposal; print('DRY_RUN_SERVICE_IMPORT_OK')"
