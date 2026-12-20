# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.2 SSH Restrictions for the Dedicated Account Only
# Run on: LXC401
# Script 6 of chapter 5 in this part

sshd -T -C user=firewall-executor,host=vm230,addr=192.168.0.221 | grep -E '^(authorizedkeysfile|forcecommand|authenticationmethods|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|permittty|allowtcpforwarding|allowagentforwarding|x11forwarding|permittunnel|permituserrc) '
