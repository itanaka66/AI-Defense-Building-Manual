# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 1: Deciding Where to Integrate
# Section: 1.3 Service Security Settings
# Run on: VM 230
# Script 3 of chapter 1 in this part

echo "===== VM230: SERVICE SECURITY AND MODULE INTERFACE AUDIT ====="

APP="/opt/ai-defense-manager"

echo
echo "--- 1. Existing service security properties ---"
systemctl show ai-defense-manager.service \
  -p User \
  -p Group \
  -p NoNewPrivileges \
  -p ProtectSystem \
  -p ProtectHome \
  -p PrivateTmp \
  -p PrivateDevices \
  -p CapabilityBoundingSet \
  -p ReadOnlyPaths \
  -p ReadWritePaths \
  -p RestrictAddressFamilies \
  -p IPAddressDeny \
  -p DynamicUser \
  -p UMask

echo
echo "--- 2. Application module interfaces (definitions only) ---"
for f in \
  "$APP/app/main.py" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  "$APP/app/api/wazuh.py" \
  "$APP/app/api/analysis.py"; do
    if [ -f "$f" ]; then
        echo
        echo "FILE=$f"
        grep -nE '^(async[[:space:]]+)?def[[:space:]]|^class[[:space:]]' "$f" |
          head -n 100 || true
    fi
done

echo
echo "--- 3. Service and application file ownership ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' \
  "$APP/app" \
  "$APP/app/main.py" \
  "$APP/app/services" \
  "$APP/app/services/analysis_history.py" \
  "$APP/app/services/wazuh_relay.py" \
  /etc/systemd/system/ai-defense-manager.service

echo
echo "SOURCE_CODE_CONTENT_DISPLAYED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_STATE_CHANGED=NO"
echo "FILES_MODIFIED=NO"
