# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 2: The Run-As User and Runtime Environment
# Section: 2.1 A Dedicated User
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin ai-defense-relay
