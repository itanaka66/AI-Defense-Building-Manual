# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: locate the shadow AI analysis test files
# Changes: none (read-only)
find /var/tmp/ai-defense-manager-shadow/tests -maxdepth 1 -type f -name '*analysis*' -print
