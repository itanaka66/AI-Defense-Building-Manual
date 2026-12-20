# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.3 Restarting SSH
# Run on: LXC401
# Script 11 of chapter 5 in this part

sshd -T -C user=firewall-executor,host=vm230,addr=192.168.0.221 | grep -E '^(pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|authenticationmethods|forcecommand|authorizedkeysfile|permittty|allowtcpforwarding|allowagentforwarding|x11forwarding|permittunnel|permituserrc) '
