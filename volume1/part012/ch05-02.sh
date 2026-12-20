# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.1 Wazuh API Listening and Response
# Run on: security-core VM 220 (root)
# Script 2 of chapter 5 in this part

curl -k -sS -o /dev/null -w 'HTTP_STATUS=%{http_code}\n' --max-time 5 https://127.0.0.1:55000/
