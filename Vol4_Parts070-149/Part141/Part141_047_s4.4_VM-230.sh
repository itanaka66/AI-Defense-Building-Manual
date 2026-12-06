# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the import of the execution verification router
# Changes: adds 1 import line to main.py

sed -i '/^from app.api.recovery import router as recovery_router$/a from app.api.execution_verifications import router as execution_verifications_router' /opt/ai-defense-manager/app/main.py
