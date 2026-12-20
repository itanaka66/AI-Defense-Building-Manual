# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 4: Issuing a Token Just for Approval
# Section: 4.2 Issuing It
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m app.cli.api_tokens issue \
  --name ai-defense-approval-operator \
  --scopes approve \
  --expires-in-days 90 \
  --output /root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
