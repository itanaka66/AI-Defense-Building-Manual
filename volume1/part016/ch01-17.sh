# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 1: Checking the Current Application
# Section: 1.5 Users and Permissions
# Run on: ai-defense-manager VM 230 (root)
# Script 17 of chapter 1 in this part

/opt/ai-defense-manager/venv/bin/python -c 'import fastapi,httpx,pydantic,pydantic_settings; print("FastAPI",fastapi.__version__); print("httpx",httpx.__version__); print("Pydantic",pydantic.__version__); print("DEPENDENCIES_OK")'
