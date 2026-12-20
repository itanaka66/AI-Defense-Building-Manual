# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 2: A Temporary Verify-Only Operation
# Section: 2.1 Saving the Executor
# Run on: LXC401
# Script 1 of chapter 2 in this part

cp -a /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-verify-only-20261213 && sha256sum /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-verify-only-20261213
