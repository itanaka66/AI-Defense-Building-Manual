# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 6: Applying It to the Service
# Section: 6.2 Restarting
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 6 in this part

curl -sS -i 'http://127.0.0.1:8000/api/v1/wazuh/events?limit=5&since_minutes=60'
