# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 2: Verifying the SSH Host Key
# Section: 2.2 Comparing with the Key Obtained on VM 230
# Run on: VM 230
# Script 4 of chapter 2 in this part

find /root/.ssh /home/aidefense/.ssh -maxdepth 1 -type f -name '*.pub' -exec ssh-keygen -lf {} \; 2>/dev/null
