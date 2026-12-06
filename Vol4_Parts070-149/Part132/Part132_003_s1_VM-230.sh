# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check route registration and public endpoints in the FastAPI app
# Changes: none

sed -n '1,280p' /var/tmp/ai-defense-manager-shadow/app/main.py
