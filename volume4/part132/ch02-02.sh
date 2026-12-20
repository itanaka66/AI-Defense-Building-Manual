# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.1 Creating the Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: check the libraries needed to test ASGI middleware
# Changes: none

runuser -u ai-defense -- sh -c '/opt/ai-defense-manager/venv/bin/python -c "import fastapi, starlette, httpx; print(\"fastapi\", fastapi.__version__); print(\"starlette\", starlette.__version__); print(\"httpx\", httpx.__version__)"'
