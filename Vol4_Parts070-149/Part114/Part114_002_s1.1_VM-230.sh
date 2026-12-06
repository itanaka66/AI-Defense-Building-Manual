# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the syntax check result of the dry-run API
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/dry_runs.py
echo "PY_COMPILE_EXIT_CODE=$?"
