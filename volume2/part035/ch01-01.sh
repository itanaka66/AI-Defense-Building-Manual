# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 1: Preparing the Rule Tests
# Section: 1.1 promtool's Features
# Run on: pve
# Script 1 of chapter 1 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
promtool --version

echo
echo "===== RULE TEST HELP ====="
promtool test rules --help
'
