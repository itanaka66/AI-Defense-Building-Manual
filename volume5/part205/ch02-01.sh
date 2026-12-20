# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 2: Account and Directories
# Run on: LXC401
# Script 1 of chapter 2 in this part

groupadd --system firewall-executor-test && useradd --system --gid firewall-executor-test --home-dir /var/lib/firewall-executor-test --create-home --shell /usr/sbin/nologin firewall-executor-test && id firewall-executor-test && stat -c '%U:%G %a %n' /var/lib/firewall-executor-test
