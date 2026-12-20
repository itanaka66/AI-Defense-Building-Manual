# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.1 A Dedicated User
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

getent passwd ai-defense-relay || echo "SERVICE_USER_NOT_FOUND"
