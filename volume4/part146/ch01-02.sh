# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 1: Authentication and Permission Tests
# Section: 1.2 Insufficient Scope (403)
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check that the production approval token file exists and its permissions
# Changes: none (metadata only; the secret value is not shown)
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' /root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
