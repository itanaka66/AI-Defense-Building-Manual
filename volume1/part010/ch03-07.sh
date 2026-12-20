# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 3: OS Updates and Initial Checks
# Section: 3.2 SSH State
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 3 in this part

sshd -T | grep -E '^(permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitemptyPasswords|allowtcpforwarding|maxauthtries)'
