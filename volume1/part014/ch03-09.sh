# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.3 Checking the Listening State
# Run on: security-core VM 220 (root)
# Script 9 of chapter 3 in this part

ss -lntp | grep -E '(:8765[[:space:]]|:8765$)' || echo "PORT_8765_AVAILABLE"
