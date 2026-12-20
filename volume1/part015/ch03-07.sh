# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.3 Registering the Public Key
# Run on: VM 220
# Script 7 of chapter 3 in this part

printf '%s\n' 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBaZH9cnizGM2IlYlXTJMzl4T3ZdctkIEDw2xdGRafwW ai-defense-transfer-vm230' > /etc/ssh/authorized_keys/ai-defense-transfer && chown root:root /etc/ssh/authorized_keys/ai-defense-transfer && chmod 600 /etc/ssh/authorized_keys/ai-defense-transfer && ssh-keygen -lf /etc/ssh/authorized_keys/ai-defense-transfer
