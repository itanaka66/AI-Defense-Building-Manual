# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.3 API Tests and DB Initialization
# Run on: VM 230
# Script 17 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the API tests use the client
# Changes: none

grep -R -n --include='test_*.py' -E 'TestClient|ASGITransport|httpx\.Client|httpx\.AsyncClient' /opt/ai-defense-manager/tests
