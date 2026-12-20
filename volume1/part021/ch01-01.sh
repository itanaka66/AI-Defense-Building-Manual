# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 1: The Current State of SSH
# Run on: VM 230
# Script 1 of chapter 1 in this part

sshd -T | grep -E '^(permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|authenticationmethods|allowusers|denyusers) '
