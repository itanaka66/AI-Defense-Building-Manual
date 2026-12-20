# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 120 — Chapter 5: Calling the Analysis APIs with a Token Without a Principal ID
# Section: 5.2 The Wazuh Analysis API
# Run on: VM 230
# Script 6 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check with all shadow tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v
