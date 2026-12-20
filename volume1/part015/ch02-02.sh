# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 2: Verifying the SSH Host Key
# Section: 2.2 Comparing with the Key Obtained on VM 230
# Run on: VM 230
# Script 2 of chapter 2 in this part

ssh-keyscan -T 5 -t ed25519 192.168.0.220 2>/dev/null | ssh-keygen -lf -
