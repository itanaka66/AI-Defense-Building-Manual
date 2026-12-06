# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: identify the tests related to action decisions and policy
# Changes: none (file list only)
find /opt/ai-defense-manager/tests -maxdepth 1 -type f -printf '%f\n' | sort
