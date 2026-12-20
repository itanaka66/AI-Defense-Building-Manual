# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 2: Building the API
# Section: 2.3 Confirming That Authentication Is Required
# Run on: VM 230
# Script 7 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from fastapi.testclient import TestClient; from app.main import app; c=TestClient(app); r=c.post("/api/v1/firewall-authorizations/not-a-uuid"); print("status:",r.status_code); print("body:",r.text[:500])'
