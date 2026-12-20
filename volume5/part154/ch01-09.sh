# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 1: Saving the Current Settings
# Section: 1.4 Recording the Hashes
# Run on: LXC401
# Script 9 of chapter 1 in this part

cd /var/backups/nftables && sha256sum -c SHA256SUMS
