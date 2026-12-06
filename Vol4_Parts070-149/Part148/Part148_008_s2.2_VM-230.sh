# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the input schema needed for the shadow real-inference test
# Changes: none (read-only)
sed -n '1,180p' /var/tmp/ai-defense-manager-shadow/app/schemas/analysis.py
