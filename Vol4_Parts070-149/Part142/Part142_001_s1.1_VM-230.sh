# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production test layout and test files
# Changes: none

find /opt/ai-defense-manager -maxdepth 2 -type d -name 'tests' -print
