# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 2: Installing the Drop-in Files
# Run on: VM 230
# Script 2 of chapter 2 in this part

for file in /etc/systemd/system/ai-defense-firewall-authorization-transport.service.d/hardening.conf /etc/systemd/system/ai-defense-firewall-claim-transport.service.d/hardening.conf; do printf '\n--- %s ---\n' "$file"; stat -c 'owner=%U:%G mode=%a size=%s' "$file"; cat "$file"; done
