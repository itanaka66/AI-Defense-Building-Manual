# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.1 A Dedicated User
# Run on: VM 220
# Script 3 of chapter 3 in this part

grep -nE '^[[:space:]]*(Include|Subsystem|Match|AuthorizedKeysFile|ChrootDirectory|ForceCommand|PubkeyAuthentication|PasswordAuthentication)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null
