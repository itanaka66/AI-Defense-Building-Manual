# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the action conversion and decision logic of the Defense Policy
# Changes: none (read-only)
sed -n '1,180p' /opt/ai-defense-manager/app/agents/defense_policy.py
