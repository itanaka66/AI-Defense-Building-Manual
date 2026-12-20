# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 17 — Chapter 2: The systemd Service
# Section: 2.3 Starting
# Run on: VM 230
# Script 7 of chapter 2 in this part

ss -lntp '( sport = :8000 )' && curl --fail --silent --show-error --max-time 5 http://127.0.0.1:8000/health
