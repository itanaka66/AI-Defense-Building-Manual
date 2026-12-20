# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 214 — Chapter 4: Checking in an Isolated Environment
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -m py_compile /usr/local/libexec/firewall-executor-test/firewall_nftables.py && grep -nE 'expires_ms|expires_seconds|def inspect_block_details|def block_ip|def unblock_ip' /usr/local/libexec/firewall-executor-test/firewall_nftables.py && sha256sum /usr/local/libexec/firewall-executor-test/firewall_nftables.py
