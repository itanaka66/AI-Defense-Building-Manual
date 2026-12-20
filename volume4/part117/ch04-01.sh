# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 4: Differences Between Production and the Shadow
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of the API token CLI
# Changes: none (read-only)

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "=== FILE STATUS ==="
ls -l "$PROD/app/cli/api_tokens.py" "$SHADOW/app/cli/api_tokens.py" 2>&1

echo "=== CLI DIFF ==="
diff -u \
  "$PROD/app/cli/api_tokens.py" \
  "$SHADOW/app/cli/api_tokens.py"
