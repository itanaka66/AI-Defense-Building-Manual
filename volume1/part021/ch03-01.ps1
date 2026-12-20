# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 3: Registering the Public Key on VM 230
# Section: 3.1 Sending the Public Key
# Run on: Windows
# Script 1 of chapter 3 in this part

scp "$env:USERPROFILE\.ssh\rsa_private_derived.pub" aidefense@192.168.0.33:/tmp/aidefense_rsa_public.pub
