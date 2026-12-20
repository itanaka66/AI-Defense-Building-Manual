# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 1: The Signing Module and the Key
# Run on: LXC401
# Script 1 of chapter 1 in this part

install -o root -g root -m 644 /usr/local/libexec/firewall-executor-test/firewall_inspect_signing.py /usr/local/libexec/firewall_inspect_signing.py && stat -c '%U:%G %a %n' /usr/local/libexec/firewall_inspect_signing.py && sha256sum /usr/local/libexec/firewall_inspect_signing.py
