# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 1: The Current State of SSH
# Run on: VM 230
# Script 3 of chapter 1 in this part

grep -RniE '^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|AuthenticationMethods|AllowUsers|DenyUsers)[[:space:]]+' /etc/ssh/sshd_config /etc/ssh/sshd_config.d 2>/dev/null
