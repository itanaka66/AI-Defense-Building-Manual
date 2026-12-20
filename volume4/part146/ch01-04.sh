# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 1: Authentication and Permission Tests
# Section: 1.3 The Analysis Token (422)
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check authentication and the analyze scope of the production ai-defense-client
# Changes: none (stops at input validation with an invalid empty input)
python3 -c 'import urllib.request,urllib.error,pathlib; t=pathlib.Path("/root/ai-defense-client.token").read_text().strip(); req=urllib.request.Request("http://127.0.0.1:8000/api/v1/analysis",data=b"{}",headers={"Content-Type":"application/json","Authorization":"Bearer "+t},method="POST"); exec("try:\n r=urllib.request.urlopen(req,timeout=10); print(\"STATUS:\",r.status); print(\"BODY:\",r.read().decode())\nexcept urllib.error.HTTPError as e:\n print(\"STATUS:\",e.code); print(\"BODY:\",e.read().decode())")'
