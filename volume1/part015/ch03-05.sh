# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.2 A Transfer-Only Key
# Run on: VM 230
# Script 5 of chapter 3 in this part

test ! -e /root/.ssh/ai-defense-transfer && test ! -e /root/.ssh/ai-defense-transfer.pub && ssh-keygen -q -t ed25519 -N '' -C 'ai-defense-transfer-vm230' -f /root/.ssh/ai-defense-transfer && chmod 600 /root/.ssh/ai-defense-transfer && chmod 644 /root/.ssh/ai-defense-transfer.pub && echo "DEDICATED_TRANSFER_KEY_CREATED"
