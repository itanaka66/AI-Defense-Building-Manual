# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 1: Saving the Current Settings
# Section: 1.4 Recording the Hashes
# Run on: LXC401
# Script 8 of chapter 1 in this part

sha256sum /var/backups/nftables/nftables.conf.pre-dynamic-block /var/backups/nftables/ruleset.pre-dynamic-block.nft > /var/backups/nftables/SHA256SUMS
