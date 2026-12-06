# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check API router imports and registration
# Changes: none

grep -n -E 'execution|include_router|from app.api' /opt/ai-defense-manager/app/main.py
