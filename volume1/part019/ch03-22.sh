# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.10 Checking the Diff and Applying
# Run on: ai-defense-manager VM 230 (root)
# Script 22 of chapter 3 in this part

curl -sS http://127.0.0.1:8000/api/v1/wazuh/events?limit=5\&since_minutes=60
