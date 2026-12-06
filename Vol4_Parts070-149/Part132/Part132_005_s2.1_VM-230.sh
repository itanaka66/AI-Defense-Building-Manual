# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: check the libraries needed to test ASGI middleware
# Changes: none

runuser -u ai-defense -- sh -c '/opt/ai-defense-manager/venv/bin/python -c "import fastapi, starlette, httpx; print(\"fastapi\", fastapi.__version__); print(\"starlette\", starlette.__version__); print(\"httpx\", httpx.__version__)"'
