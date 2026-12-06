# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check imports and router registration for duplicates and placement
# Changes: none

grep -n -E 'execution_verifications_router|execution_verifications import' /opt/ai-defense-manager/app/main.py
