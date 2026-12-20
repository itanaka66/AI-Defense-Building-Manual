# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 251 — Chapter 1: Test SSH
# Run on: VM 230
# Script 2 of chapter 1 in this part

printf '%s\n' '192.168.0.250 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILi0tCYHbXC0t8920l8Q4P6pjEqiN4XfpBsJuDA9GjeT' > /etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts && chown ai-defense:ai-defense /etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts && chmod 600 /etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts && stat -c '%A %a %U:%G %n' /etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts && ssh-keygen -lf /etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts
