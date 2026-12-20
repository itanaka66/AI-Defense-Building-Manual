# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.1 Symptoms
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 1 in this part

curl -sS -X POST http://127.0.0.1:8000/api/v1/wazuh/analyze \
  -H 'Content-Type: application/json' \
  -d '{"limit":5,"since_minutes":60,"requested_language":"ja"}'
