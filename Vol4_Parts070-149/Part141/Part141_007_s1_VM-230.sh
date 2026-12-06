# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the difference between the production version and the version to install
# Changes: none

diff -u /opt/ai-defense-manager/app/api/recovery.py /var/tmp/recovery.production.py
