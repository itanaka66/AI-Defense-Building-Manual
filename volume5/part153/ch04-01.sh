# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 4: Allowing Only the Executor with sudo
# Section: 4.1 sudoers
# Run on: LXC401
# Script 1 of chapter 4 in this part

printf '%s\n' 'Defaults:firewall-executor !setenv' 'firewall-executor ALL=(root) NOPASSWD: /usr/local/libexec/firewall-executor ""' > /etc/sudoers.d/firewall-executor && chmod 440 /etc/sudoers.d/firewall-executor && visudo -cf /etc/sudoers.d/firewall-executor
