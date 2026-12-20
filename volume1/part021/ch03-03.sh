# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 3: Registering the Public Key on VM 230
# Section: 3.2 Checking the Fingerprint and Registering
# Run on: VM 230
# Script 3 of chapter 3 in this part

install -o aidefense -g aidefense -m 600 /tmp/aidefense_rsa_public.pub /home/aidefense/.ssh/authorized_keys
