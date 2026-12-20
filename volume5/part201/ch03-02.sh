# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 201 — Chapter 3: Installing the systemd Units
# Run on: VM 230
# Script 2 of chapter 3 in this part

printf '%s\n' '--- SERVICE ---' && ls -l /etc/systemd/system/ai-defense-firewall-claim-transport.service && sed -n '1,180p' /etc/systemd/system/ai-defense-firewall-claim-transport.service && printf '\n%s\n' '--- TIMER ---' && ls -l /etc/systemd/system/ai-defense-firewall-claim-transport.timer && sed -n '1,120p' /etc/systemd/system/ai-defense-firewall-claim-transport.timer && printf '\n%s\n' '--- ENABLEMENT STATE ---' && systemctl is-enabled ai-defense-firewall-claim-transport.timer 2>&1; systemctl is-active ai-defense-firewall-claim-transport.timer 2>&1
