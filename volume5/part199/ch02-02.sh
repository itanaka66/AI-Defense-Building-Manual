# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 2: Building the Schema Check
# Section: 2.2 Taking a Backup
# Run on: LXC401
# Script 2 of chapter 2 in this part

set -eu
f=/usr/local/libexec/firewall_authorization_db.py
b="${f}.pre-claim-schema-validation"
test ! -e "$b"
cp -a "$f" "$b"
sha256sum "$f" "$b"
cmp -s "$f" "$b"
echo BACKUP_VERIFIED
