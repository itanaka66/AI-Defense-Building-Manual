# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 2: Stricter Read-Back
# Section: 2.1 Taking a Backup
# Run on: LXC401
# Script 1 of chapter 2 in this part

install -m 0600 /usr/local/libexec/firewall-executor-test/firewall_nftables.py /usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-idempotency-20261217 && sha256sum /usr/local/libexec/firewall-executor-test/firewall_nftables.py /usr/local/libexec/firewall-executor-test/firewall_nftables.py.pre-idempotency-20261217
