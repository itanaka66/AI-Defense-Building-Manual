# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 4: Running Periodically
# Run on: VM 230
# Script 1 of chapter 4 in this part

printf '%s\n' '--- SERVICE UNIT ---' && systemctl cat ai-defense-firewall-inspect-worker.service && printf '%s\n' '--- TIMER UNIT ---' && systemctl cat ai-defense-firewall-inspect-worker.timer && printf '%s\n' '--- CURRENT STATE ---' && systemctl is-enabled ai-defense-firewall-inspect-worker.timer; systemctl is-active ai-defense-firewall-inspect-worker.timer; systemctl is-active ai-defense-firewall-inspect-worker.service
