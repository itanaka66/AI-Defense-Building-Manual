# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.1 Restoring the SSH Settings
# Run on: VM 220
# Script 3 of chapter 6 in this part

systemctl reload ssh.service && echo "SSH_CONFIG_RELOADED"
