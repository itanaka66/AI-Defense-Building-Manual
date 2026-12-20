# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.4 SSH Settings
# Run on: VM 220
# Script 11 of chapter 3 in this part

sshd -T -C user=ai-defense-transfer,host=192.168.0.33,addr=192.168.0.33 | grep -E '^(chrootdirectory|forcecommand|authorizedkeysfile|authenticationmethods|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|permittty|allowtcpforwarding|allowagentforwarding|x11forwarding|permittunnel|permituserrc) '
