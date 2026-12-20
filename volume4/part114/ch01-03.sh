# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 1: Building the API
# Section: 1.2 Registering It in main.py
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: register the dry-run API router in the app
# Changes: shadow only (add the import and registration to main.py)

cd /var/tmp/ai-defense-manager-shadow || exit 1

sed -i '/from app.api.executions import router as executions_router/a from app.api.dry_runs import router as dry_runs_router' app/main.py

sed -i '/app.include_router(executions_router)/a app.include_router(dry_runs_router)' app/main.py

/opt/ai-defense-manager/venv/bin/python -m py_compile app/main.py

grep -n 'dry_runs_router' app/main.py
