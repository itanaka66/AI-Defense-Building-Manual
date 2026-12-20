# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 3: Registering the Public Key on VM 230
# Section: 3.2 Checking the Fingerprint and Registering
# Run on: VM 230
# Script 4 of chapter 3 in this part

ssh-keygen -lf /home/aidefense/.ssh/authorized_keys && stat -c 'Owner=%U:%G Mode=%a Size=%s' /home/aidefense/.ssh/authorized_keys && namei -l /home/aidefense/.ssh/authorized_keys
