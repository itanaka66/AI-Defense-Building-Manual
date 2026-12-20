# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 1: Taking Backups
# Run on: LXC401
# Script 1 of chapter 1 in this part

test ! -e /usr/local/libexec/firewall-executor.pre-inspect-signing-20261219 && test ! -e /usr/local/libexec/firewall-executor-test/firewall-executor-test.pre-inspect-signing-20261219 && cp -a /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-inspect-signing-20261219 && cp -a /usr/local/libexec/firewall-executor-test/firewall-executor-test /usr/local/libexec/firewall-executor-test/firewall-executor-test.pre-inspect-signing-20261219 && sha256sum /usr/local/libexec/firewall-executor /usr/local/libexec/firewall-executor.pre-inspect-signing-20261219 /usr/local/libexec/firewall-executor-test/firewall-executor-test /usr/local/libexec/firewall-executor-test/firewall-executor-test.pre-inspect-signing-20261219
