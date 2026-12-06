# Run on: ai-defense-manager VM
# Run as: root
# Purpose: inventory of backup and saved files in the shadow
# Changes: none

find /var/tmp/ai-defense-manager-shadow -type f \( -name '*.bak*' -o -name '*.pre-*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n'
