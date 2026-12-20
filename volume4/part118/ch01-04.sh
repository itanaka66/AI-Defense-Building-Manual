# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 118 — Chapter 1: Fixing require_identity()
# Section: 1.3 Records
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: record the hashes of the authentication files fixed this time
# Changes: none (read-only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

sha256sum \
  app/core/api_auth.py \
  tests/test_api_auth.py
