# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 11 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check dependencies on external test libraries
# Changes: none

grep -R -n --include='test_*.py' -E '^(import|from) (pytest|pytest_asyncio|anyio|respx|freezegun|httpx_mock|faker|hypothesis)' /var/tmp/ai-defense-manager-shadow/tests
