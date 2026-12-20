# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 22 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the import of the execution verification router
# Changes: adds 1 import line to main.py

sed -i '/^from app.api.recovery import router as recovery_router$/a from app.api.execution_verifications import router as execution_verifications_router' /opt/ai-defense-manager/app/main.py
