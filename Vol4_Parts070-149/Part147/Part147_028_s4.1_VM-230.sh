# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: production API readiness check
# Changes: none (HTTP GET only)
curl -sS -i http://127.0.0.1:8000/ready
