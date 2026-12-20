# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.5 Checking the Diff and Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 11 of chapter 2 in this part

curl -sS -i -X POST http://127.0.0.1:8000/api/v1/wazuh/analyze -H 'Content-Type: application/json' -d '{}'
