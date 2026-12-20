# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 4: Running Periodically
# Run on: VM 230
# Script 2 of chapter 4 in this part

systemctl daemon-reload && systemctl enable --now ai-defense-firewall-inspect-worker.timer
