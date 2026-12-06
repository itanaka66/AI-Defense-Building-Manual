# Run on: ai-defense-manager VM
# Run as: root
# Purpose: register the execution verification API router with FastAPI
# Changes: adds 1 router registration line to main.py

sed -i '/^app.include_router(recovery_router)$/a app.include_router(execution_verifications_router)' /opt/ai-defense-manager/app/main.py
