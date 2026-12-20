# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.2 Deleting the User and Files
# Run on: VM 220
# Script 4 of chapter 6 in this part

pgrep -af 'sshd: ai-defense-transfer' || echo "NO_ACTIVE_TRANSFER_SESSIONS"
