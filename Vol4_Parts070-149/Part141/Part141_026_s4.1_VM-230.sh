# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify the execution verification API file name
# Changes: none

find /opt/ai-defense-manager/app/api -maxdepth 1 -type f -name '*.py' -printf '%f\n' | sort
