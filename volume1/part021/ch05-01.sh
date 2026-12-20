# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 21 — Chapter 5: Stopping Password Authentication and Root Login
# Section: 5.1 The Order in Which Settings Are Read
# Run on: VM 230
# Script 1 of chapter 5 in this part

sshd -T | grep -E '^(permitrootlogin|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|authenticationmethods|allowusers|allowgroups|authorizedkeysfile) '
