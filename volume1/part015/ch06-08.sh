# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.3 Confirming That the Relay Is Still Running
# Run on: VM 220
# Script 8 of chapter 6 in this part

systemctl is-active ai-defense-relay.service && ss -lntp '( sport = :8765 )'
