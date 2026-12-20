# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.1 A Dedicated User
# Run on: VM 220
# Script 2 of chapter 3 in this part

useradd --system --home-dir /srv/ai-defense-transfer --shell /usr/sbin/nologin --no-create-home ai-defense-transfer && install -d -o root -g root -m 755 /srv/ai-defense-transfer && install -d -o ai-defense-transfer -g ai-defense-transfer -m 700 /srv/ai-defense-transfer/incoming && passwd -l ai-defense-transfer && echo "TRANSFER_USER_CREATED"
