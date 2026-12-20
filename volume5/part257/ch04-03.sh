# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 4: Running Periodically
# Run on: VM 230
# Script 3 of chapter 4 in this part

printf '%s\n' '--- TIMER ---' && systemctl status --no-pager ai-defense-firewall-inspect-worker.timer && printf '%s\n' '--- SERVICE ---' && systemctl status --no-pager ai-defense-firewall-inspect-worker.service && printf '%s\n' '--- RECENT LOG ---' && journalctl -u ai-defense-firewall-inspect-worker.service -n 30 --no-pager
