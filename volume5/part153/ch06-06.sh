# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 6: Verifying and Registering the Host Key
# Section: 6.2 Fetching It from VM 230 and Comparing
# Run on: VM 230
# Script 6 of chapter 6 in this part

stat -c '%A %a %U:%G %n' /etc/ai-defense-manager/credentials/firewall-executor_known_hosts && ssh-keygen -lf /etc/ai-defense-manager/credentials/firewall-executor_known_hosts
