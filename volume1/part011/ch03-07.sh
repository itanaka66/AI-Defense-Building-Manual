# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 3: Base Packages
# Section: 3.2 Checking
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 3 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c "import fastapi, uvicorn, pydantic, pydantic_settings, httpx; print('FastAPI:', fastapi.__version__); print('Uvicorn:', uvicorn.__version__); print('Pydantic:', pydantic.__version__); print('HTTPX:', httpx.__version__); print('IMPORT_OK')"
