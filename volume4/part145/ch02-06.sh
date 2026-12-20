# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.3 Migrating
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Account: root (processing runs as the ai-defense user)
# Purpose: production DB schema migration
# Changes: schemas of audit_logs, analysis_runs, execution_records, execution_verifications and api_tokens

cd /opt/ai-defense-manager && runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'from app.services.analysis_history import initialize_database; from app.services.api_tokens import initialize_api_token_store; initialize_database(); print("analysis/execution/verification schema migration: OK"); initialize_api_token_store(); print("api_tokens schema migration: OK")'
