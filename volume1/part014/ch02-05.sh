# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.2 A Python Virtual Environment
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

python3 -c 'import sys; print(sys.version); import fastapi,uvicorn,httpx; print("FASTAPI",fastapi.__version__); print("UVICORN",uvicorn.__version__); print("HTTPX",httpx.__version__)'
