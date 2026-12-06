# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of main.py
# Changes: none (read-only)

diff -u \
  /opt/ai-defense-manager/app/main.py \
  /var/tmp/ai-defense-manager-shadow/app/main.py
