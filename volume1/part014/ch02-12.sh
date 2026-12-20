# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.2 A Python Virtual Environment
# Run on: security-core VM 220 (root)
# Script 12 of chapter 2 in this part

runuser -u ai-defense-relay -- /opt/ai-defense-relay/venv/bin/python -c 'import http.server,ssl,urllib.request,json,ipaddress; print("HTTPS_SERVER_AND_REQUIRED_STDLIB_AVAILABLE")'
