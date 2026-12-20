# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.1 Management Screen, HTTPS and API
# Run on: PVE host
# Script 4 of chapter 3 in this part

pct exec 401 -- curl -sS -o /dev/null -w 'NPM API HTTP %{http_code}\n' --connect-timeout 5 http://127.0.0.1:81/api/
