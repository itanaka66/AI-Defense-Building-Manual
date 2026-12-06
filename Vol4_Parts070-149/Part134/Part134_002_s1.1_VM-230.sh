# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the foreign key constraint and immutability triggers of the verification history table
# Changes: none

sed -n '1,110p' /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
