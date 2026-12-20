# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 2: systemd Units
# Section: 2.3 Argument Validation and the Lock
# Run on: VM 230
# Script 3 of chapter 2 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m app.cli.firewall_authorization_transport --db-path /opt/ai-defense-manager/data/ai-defense.db --limit 0
