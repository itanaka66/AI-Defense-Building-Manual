# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check source differences of the authentication base between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/core/api_auth.py /var/tmp/ai-defense-manager-shadow/app/core/api_auth.py
