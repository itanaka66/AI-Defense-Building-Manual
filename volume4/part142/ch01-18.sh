# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.3 API Tests and DB Initialization
# Run on: VM 230
# Script 18 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check calls to DB initialization and startup processing in tests
# Changes: none

grep -R -n --include='test_*.py' -E 'initialize_database|initialize_api_token_store|startup\(|lifespan|ai-defense\.db' /opt/ai-defense-manager/tests
