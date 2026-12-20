# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.2 Deleting the User and Files
# Run on: VM 220
# Script 6 of chapter 6 in this part

getent passwd ai-defense-transfer || echo "TRANSFER_USER_REMOVED"; getent group ai-defense-transfer || echo "TRANSFER_GROUP_REMOVED"; ls -ld /srv/ai-defense-transfer 2>&1
