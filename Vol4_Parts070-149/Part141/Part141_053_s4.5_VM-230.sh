# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check all API paths and HTTP methods of the registered routers
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; [(print(type(item).__name__, getattr(route, "path", None), getattr(route, "methods", None))) for item in app.routes for route in getattr(getattr(item, "original_router", None), "routes", [])]'
