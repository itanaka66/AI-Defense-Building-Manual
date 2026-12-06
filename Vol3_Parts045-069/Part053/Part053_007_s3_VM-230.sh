echo "===== VM230: SERVICE SANDBOX AND CONFIGURATION AUDIT ====="

echo
echo "--- Service security properties ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p NoNewPrivileges \
  -p PrivateTmp -p PrivateDevices \
  -p ProtectSystem -p ProtectHome \
  -p ReadWritePaths -p ReadOnlyPaths \
  -p RestrictAddressFamilies \
  -p CapabilityBoundingSet \
  -p AmbientCapabilities \
  -p SystemCallFilter \
  -p ProtectKernelTunables \
  -p ProtectKernelModules \
  -p ProtectControlGroups

echo
echo "--- Unit file (environment values redacted) ---"
UNIT="$(systemctl show ai-defense-manager.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    sed -E \
      -e '/^[[:space:]]*Environment=/s/=.*/=<REDACTED>/' \
      -e '/^[[:space:]]*EnvironmentFile=/s/=.*/=<REDACTED>/' \
      "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- Configuration declarations (values redacted) ---"
grep -nE '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*:' \
  /opt/ai-defense-manager/app/core/config.py |
  sed -E 's/(:|=).*/\1 <VALUE_REDACTED>/'

echo
echo "--- Sensitive output guard ---"
echo "CREDENTIAL_VALUES=NOT_DISPLAYED"
echo "ENVIRONMENT_VALUES=NOT_DISPLAYED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
