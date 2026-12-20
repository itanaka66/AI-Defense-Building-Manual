# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 1: Creating a Dedicated Account on LXC401
# Section: 1.1 Current SSH Settings
# Run on: PVE host
# Script 1 of chapter 1 in this part

pct exec 401 -- sshd -T | grep -E '^(permitrootlogin|pubkeyauthentication|passwordauthentication|allowusers|authenticationmethods) '
