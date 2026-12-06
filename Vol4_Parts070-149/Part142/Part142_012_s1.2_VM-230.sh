# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether test-related libraries exist in the production venv
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m pip show pytest pytest-asyncio anyio httpx
