# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 4: SSH Keys
# Section: 4.4 Registering the Host Key
# Run on: LXC401
# Script 4 of chapter 4 in this part

printf '%s\n' '--- SSH HOST ED25519 FINGERPRINT ---' && ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub && printf '%s\n' '--- PUBLIC KEY ---' && cat /etc/ssh/ssh_host_ed25519_key.pub
