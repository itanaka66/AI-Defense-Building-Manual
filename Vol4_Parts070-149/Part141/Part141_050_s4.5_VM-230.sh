# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check importing the FastAPI app and the execution verification API route registration
# Changes: none

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from app.main import app; routes = [route.path for route in app.routes]; target = "/api/v1/execution-verifications/{execution_id}"; print("route_registered:", target in routes); print("matching_routes:", [path for path in routes if "execution-verifications" in path])'
