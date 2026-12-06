# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the event_sanitizer.py difference between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/app/services/event_sanitizer.py /var/tmp/ai-defense-manager-shadow/app/services/event_sanitizer.py
