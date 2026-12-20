# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.5 Checking with a New Connection
# Run on: Windows
# Script 11 of chapter 5 in this part

ssh -i "$env:USERPROFILE\.ssh\rsa_private_openssh" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey -o PasswordAuthentication=no aidefense@192.168.0.33
