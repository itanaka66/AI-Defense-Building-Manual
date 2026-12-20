# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 1: Authentication and Permission Tests
# Section: 1.1 No Authentication (401)
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: test that the production Analysis API rejects unauthenticated access
# Changes: none (HTTP POST; confirms authentication rejection)
python3 -c 'import urllib.request,urllib.error; req=urllib.request.Request("http://127.0.0.1:8000/api/v1/analysis",data=b"{}",headers={"Content-Type":"application/json"},method="POST"); exec("try:\n r=urllib.request.urlopen(req,timeout=10); print(\"STATUS:\",r.status); print(\"BODY:\",r.read().decode())\nexcept urllib.error.HTTPError as e:\n print(\"STATUS:\",e.code); print(\"BODY:\",e.read().decode())")'
