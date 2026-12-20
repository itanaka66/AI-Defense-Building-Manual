# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 4: Starting the Service
# Section: 4.2 Checking the Responses
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: health check and readiness check of the production API
# Changes: none (HTTP GET only)
python3 -c 'import urllib.request; paths=("/health","/ready"); exec("for path in paths:\n try:\n  r=urllib.request.urlopen(\"http://127.0.0.1:8000\"+path,timeout=5); print(path,r.status,r.read().decode())\n except Exception as e: print(path,\"ERROR\",repr(e))")'
