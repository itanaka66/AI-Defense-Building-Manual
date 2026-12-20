# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 3: Adding claim to the Executor
# Run on: LXC401
# Script 2 of chapter 3 in this part

diff -u /usr/local/libexec/firewall-executor.pre-claim-idempotency-20261215 /usr/local/libexec/firewall-executor; printf '\n===== FILE METADATA =====\n'; stat -c '%n owner=%U:%G mode=%a size=%s' /usr/local/libexec/firewall-executor; printf '\n===== SHA256 =====\n'; sha256sum /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-claim-idempotency-20261215
