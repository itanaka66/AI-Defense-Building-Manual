# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 1: Adding claim_lookup to the Executor
# Section: 1.1 Taking a Backup
# Run on: LXC401
# Script 1 of chapter 1 in this part

set -eu
src=/usr/local/libexec/firewall-executor
bak=/usr/local/libexec/firewall-executor.pre-claim-lookup-20261216
test ! -e "$bak"
cp -a "$src" "$bak"
cmp -s "$src" "$bak"
sha256sum "$src" "$bak"
printf '%s\n' 'BACKUP_VERIFIED'
