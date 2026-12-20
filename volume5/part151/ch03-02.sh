# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.1 Management Screen, HTTPS and API
# Run on: PVE host
# Script 2 of chapter 3 in this part

curl -sk -o /dev/null -w 'NPM HTTPS HTTP %{http_code}\n' --connect-timeout 5 https://192.168.0.250/
