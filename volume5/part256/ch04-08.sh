# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 8 of chapter 4 in this part

systemctl reset-failed ai-defense-firewall-inspect-worker.service && systemctl start ai-defense-firewall-inspect-worker.service; result=$?; systemctl status ai-defense-firewall-inspect-worker.service --no-pager -l; journalctl -u ai-defense-firewall-inspect-worker.service -n 30 --no-pager; exit "$result"
