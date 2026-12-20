# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 2: Installing the Drop-in Files
# Run on: VM 230
# Script 5 of chapter 2 in this part

for unit in ai-defense-firewall-authorization-transport.service ai-defense-firewall-claim-transport.service; do printf '\n--- %s ---\n' "$unit"; systemctl show "$unit" -p ProtectClock -p ProtectKernelLogs -p ProtectHostname -p ProtectProc -p ProcSubset -p RestrictRealtime -p SystemCallArchitectures -p PrivateNetwork -p RestrictAddressFamilies -p ActiveState; done; printf '\n--- TIMER STATES ---\n'; systemctl is-enabled ai-defense-firewall-authorization-transport.timer ai-defense-firewall-claim-transport.timer
