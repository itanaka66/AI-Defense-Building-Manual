# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the SecurityEvent input fields for the real-inference test
# Changes: none (read-only)
sed -n '1,200p' /var/tmp/ai-defense-manager-shadow/app/schemas/security_event.py
