# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 2: systemd
# Run on: VM 230
# Script 3 of chapter 2 in this part

systemd-analyze verify /etc/systemd/system/ai-defense-firewall-inspect-worker.service /etc/systemd/system/ai-defense-firewall-inspect-worker.timer && systemctl daemon-reload && systemctl cat ai-defense-firewall-inspect-worker.service ai-defense-firewall-inspect-worker.timer
