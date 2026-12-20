# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 1: A Dedicated Test Key Pair
# Run on: LXC401
# Script 1 of chapter 1 in this part

install -d -o root -g root -m 0700 /etc/firewall-executor-test && test ! -e /etc/firewall-executor-test/inspect-ed25519.pem && test ! -e /etc/firewall-executor-test/inspect-ed25519.pub && umask 077 && openssl genpkey -algorithm ED25519 -out /etc/firewall-executor-test/inspect-ed25519.pem && chown root:root /etc/firewall-executor-test/inspect-ed25519.pem && chmod 0600 /etc/firewall-executor-test/inspect-ed25519.pem && openssl pkey -in /etc/firewall-executor-test/inspect-ed25519.pem -pubout -out /etc/firewall-executor-test/inspect-ed25519.pub && chown root:root /etc/firewall-executor-test/inspect-ed25519.pub && chmod 0644 /etc/firewall-executor-test/inspect-ed25519.pub && stat -c '%n owner=%U:%G mode=%a size=%s' /etc/firewall-executor-test/inspect-ed25519.pem /etc/firewall-executor-test/inspect-ed25519.pub
