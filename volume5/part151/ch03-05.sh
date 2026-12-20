# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 3: Checks After Applying
# Section: 3.2 Mail Ports
# Run on: PVE host
# Script 5 of chapter 3 in this part

timeout 3 bash -c '</dev/tcp/192.168.0.250/25' && echo 'PASS: SMTP 25 OPEN' || echo 'FAIL: SMTP 25 BLOCKED'
