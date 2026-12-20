# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 6: Applying It to the Service
# Section: 6.3 Does Analysis Get Saved?
# Run on: ai-defense-manager VM 230 (root)
# Script 9 of chapter 6 in this part

curl -sS -i -X POST http://127.0.0.1:8000/api/v1/wazuh/analyze -H 'Content-Type: application/json' -d '{}'
