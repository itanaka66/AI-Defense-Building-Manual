# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the routers registered inside IncludedRouter and their paths
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; [(print(type(route).__name__, vars(route))) for route in app.routes if type(route).__name__ == "_IncludedRouter"]'
