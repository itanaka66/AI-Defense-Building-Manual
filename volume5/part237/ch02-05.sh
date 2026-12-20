# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 237 — Chapter 2: Fixing the Module
# Run on: LXC401
# Script 5 of chapter 2 in this part

sudo stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' /usr/local/libexec/firewall_inspect_snapshot.py && sudo sha256sum /usr/local/libexec/firewall_inspect_snapshot.py
