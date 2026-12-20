# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.1 Restoring the SSH Settings
# Run on: VM 220
# Script 1 of chapter 6 in this part

tail -n 22 /etc/ssh/sshd_config && getent passwd ai-defense-transfer && ls -l /etc/ssh/authorized_keys/ai-defense-transfer
