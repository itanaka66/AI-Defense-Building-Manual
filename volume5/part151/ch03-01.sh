# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.1 Management Screen, HTTPS and API
# Run on: PVE host
# Script 1 of chapter 3 in this part

curl -sS -o /dev/null -w 'NPM ADMIN HTTP %{http_code}\n' --connect-timeout 5 http://192.168.0.250:81/
