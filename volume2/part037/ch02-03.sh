# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 2: The Backup Method
# Section: 2.1 vzdump's Documentation
# Run on: pve
# Script 3 of chapter 2 in this part

zcat /usr/share/man/man1/vzdump.1.gz \
  | grep -n -E 'mode|storage|dumpdir|remove|prune|compress|bwlimit'
