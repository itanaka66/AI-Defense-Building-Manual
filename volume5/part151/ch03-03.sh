# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.1 Management Screen, HTTPS and API
# Run on: PVE host
# Script 3 of chapter 3 in this part

timeout 3 bash -c '</dev/tcp/192.168.0.250/3000' && echo 'ERROR: TCP 3000 OPEN' || echo 'PASS: TCP 3000 BLOCKED'
