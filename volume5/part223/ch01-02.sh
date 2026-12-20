# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 1: The Signing Module and the Key
# Run on: LXC401
# Script 2 of chapter 1 in this part

set -e; install -d -o root -g root -m 700 /etc/firewall-executor; umask 077; openssl genpkey -algorithm ED25519 -out /etc/firewall-executor/inspect-ed25519.pem; openssl pkey -in /etc/firewall-executor/inspect-ed25519.pem -pubout -out /etc/firewall-executor/inspect-ed25519.pub; chmod 600 /etc/firewall-executor/inspect-ed25519.pem; chmod 644 /etc/firewall-executor/inspect-ed25519.pub; chown root:root /etc/firewall-executor/inspect-ed25519.pem /etc/firewall-executor/inspect-ed25519.pub; stat -c '%U:%G %a %s %n' /etc/firewall-executor/inspect-ed25519.pem /etc/firewall-executor/inspect-ed25519.pub; openssl pkey -pubin -in /etc/firewall-executor/inspect-ed25519.pub -outform DER | sha256sum
