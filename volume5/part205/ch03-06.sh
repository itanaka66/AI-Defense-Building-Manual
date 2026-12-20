# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 3: The Test-Only Executor and DB
# Section: 3.4 Checking the Effective Configuration
# Run on: LXC401
# Script 6 of chapter 3 in this part

/usr/sbin/sshd -T -C user=firewall-executor-test,host=localhost,addr=192.168.0.221 | grep -E '^(authorizedkeysfile|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|authenticationmethods|permittty|allowtcpforwarding|allowagentforwarding|x11forwarding|permittunnel|permituserrc|forcecommand) ' && printf '%s\n' '--- SUDO RULE ---' && sudo -l -U firewall-executor-test
