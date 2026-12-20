# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 1: Token CLI Audit and the Shadow DB
# Section: 1.2 Applying the Migration to the Shadow DB
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: apply the unapplied schema migration to the shadow DB
# Changes: shadow DB only. No change to the production DB or services

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -c "from app.services.analysis_history import initialize_database; initialize_database(); print(\"SHADOW_INITIALIZATION_OK\")"'
