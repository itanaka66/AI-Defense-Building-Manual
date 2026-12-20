# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 4: Logging In with the Public Key
# Section: 4.2 Logging In with the Public Key Only
# Run on: Windows
# Script 2 of chapter 4 in this part

ssh -i "$env:USERPROFILE\.ssh\rsa_private_openssh" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey -o PasswordAuthentication=no aidefense@192.168.0.33
