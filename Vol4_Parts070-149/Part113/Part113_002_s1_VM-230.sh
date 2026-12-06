# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the syntax and import of the shadow dry-run service
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dry_run_service.py &&
/opt/ai-defense-manager/venv/bin/python -c \
  "from app.services.dry_run_service import simulate_approved_proposal; print('DRY_RUN_SERVICE_IMPORT_OK')"
