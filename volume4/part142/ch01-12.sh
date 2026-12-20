# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 1: The Test Environment
# Section: 1.2 A Test-Only venv
# Run on: VM 230
# Script 12 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check whether test-related libraries exist in the production venv
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m pip show pytest pytest-asyncio anyio httpx
