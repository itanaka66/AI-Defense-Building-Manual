# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 1: The Current State of SSH
# Section: 1.1 The State of Public Key Registration
# Run on: VM 230
# Script 5 of chapter 1 in this part

stat -c '%A (%a) %U:%G %n' /home/aidefense /home/aidefense/.ssh /home/aidefense/.ssh/authorized_keys 2>&1
