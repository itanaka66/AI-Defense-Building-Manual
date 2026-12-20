# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 2: Adding an Instruction About Confidence
# Section: 2.3 Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 2 in this part

curl -sS -i -X POST http://127.0.0.1:8000/api/v1/wazuh/analyze \
  -H 'Content-Type: application/json' \
  -d '{"limit":5,"since_minutes":60,"requested_language":"ja"}'
