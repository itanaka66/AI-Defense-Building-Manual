# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 9 of chapter 5 in this part

runuser -u ai-defense-relay -- /opt/ai-defense-relay/venv/bin/python -c 'import ast, pathlib, ssl, urllib.request, http.server; p=pathlib.Path("/opt/ai-defense-relay/relay.py"); ast.parse(p.read_text()); print("RELAY_READ_OK"); print("STANDARD_LIBRARIES_OK")'
