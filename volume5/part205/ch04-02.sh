# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 4: SSH Keys
# Section: 4.2 Installing the Public Key on LXC401
# Run on: LXC401
# Script 2 of chapter 4 in this part

install -o firewall-executor-test -g firewall-executor-test -m 0600 /dev/null /var/lib/firewall-executor-test/.ssh/authorized_keys && printf '%s\n' 'restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAZ5BwYetlt1pB6bgbSrcd4uMiKyhsWIWN9cLAys9hC/ ai-defense-manager-isolated-test' > /var/lib/firewall-executor-test/.ssh/authorized_keys && chown firewall-executor-test:firewall-executor-test /var/lib/firewall-executor-test/.ssh/authorized_keys && chmod 0600 /var/lib/firewall-executor-test/.ssh/authorized_keys && ssh-keygen -lf /var/lib/firewall-executor-test/.ssh/authorized_keys
