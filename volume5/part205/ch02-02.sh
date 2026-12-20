# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 2: Account and Directories
# Run on: LXC401
# Script 2 of chapter 2 in this part

install -d -o root -g root -m 0755 /usr/local/libexec/firewall-executor-test && install -d -o root -g root -m 0700 /var/lib/firewall-executor-test/data && install -d -o firewall-executor-test -g firewall-executor-test -m 0700 /var/lib/firewall-executor-test/.ssh && stat -c '%U:%G %a %n' /usr/local/libexec/firewall-executor-test /var/lib/firewall-executor-test /var/lib/firewall-executor-test/data /var/lib/firewall-executor-test/.ssh
