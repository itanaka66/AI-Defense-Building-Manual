# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.1 Taking a Backup
# Run on: LXC401
# Script 1 of chapter 2 in this part

set -e; src=/usr/local/libexec/firewall-executor-test/firewall_nftables.py; dst="${src}.pre-single-snapshot-20261218"; test ! -e "$dst"; cp -a "$src" "$dst"; sha256sum "$src" "$dst"; cmp -s "$src" "$dst" && echo BACKUP_VERIFY_PASS
