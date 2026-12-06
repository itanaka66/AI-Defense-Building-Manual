# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the FastAPI route structure and registration of the new API
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; print([(type(route).__name__, getattr(route, "path", None)) for route in app.routes])'
