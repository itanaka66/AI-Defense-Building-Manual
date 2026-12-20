# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.4 Registering the Router
# Run on: VM 230
# Script 23 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: register the execution verification API router with FastAPI
# Changes: adds 1 router registration line to main.py

sed -i '/^app.include_router(recovery_router)$/a app.include_router(execution_verifications_router)' /opt/ai-defense-manager/app/main.py
