# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.1 Creating the Settings File
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== SYSTEMD SERVICE CONFIG ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles --no-pager

echo
echo "===== CONFIG DIRECTORY ====="
ls -ld /etc/ai-defense-manager
ls -l /etc/ai-defense-manager

echo
echo "===== SMTP ENVIRONMENT (VALUES HIDDEN) ====="
for key in AIDM_SMTP_ENABLED AIDM_SMTP_HOST AIDM_SMTP_PORT \
  AIDM_SMTP_USERNAME AIDM_SMTP_PASSWORD AIDM_SMTP_FROM \
  AIDM_SMTP_TO AIDM_SMTP_TIMEOUT_SECONDS; do
  if grep -RqsE "^${key}=" /etc/ai-defense-manager 2>/dev/null; then
    echo "$key=SET"
  else
    echo "$key=UNSET"
  fi
done
