# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 1: Building the CLI
# Section: 1.1 ssh and Directories
# Run on: VM 230
# Script 1 of chapter 1 in this part

test -x /usr/bin/ssh && echo 'SSH_BINARY_OK' || echo 'SSH_BINARY_MISSING'; stat -c '%A %U:%G %n' /opt/ai-defense-manager /opt/ai-defense-manager/data /run/lock
