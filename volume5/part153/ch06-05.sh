# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 6: Verifying and Registering the Host Key
# Section: 6.2 Fetching It from VM 230 and Comparing
# Run on: VM 230
# Script 5 of chapter 6 in this part

cat /tmp/firewall-executor_hostkey > /etc/ai-defense-manager/credentials/firewall-executor_known_hosts && chown ai-defense:ai-defense /etc/ai-defense-manager/credentials/firewall-executor_known_hosts && chmod 600 /etc/ai-defense-manager/credentials/firewall-executor_known_hosts
