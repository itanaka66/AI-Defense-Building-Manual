# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 1: Wazuh Manager and the Relay
# Section: 1.2 The Relay's Structure
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== VM220: TLS RELAY IMPLEMENTATION DISCOVERY ====="

echo
echo "--- 1. Relay service systemd metadata ---"
systemctl show ai-defense-relay.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath \
  -p User -p Group -p WorkingDirectory \
  -p EnvironmentFiles

echo
echo "--- 2. Relay process executable and working directory ---"
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    printf 'PID=%s\n' "$PID"
    printf 'EXE='
    readlink "/proc/$PID/exe" || true
    printf 'CWD='
    readlink "/proc/$PID/cwd" || true
else
    echo "RELAY_PROCESS_NOT_FOUND"
fi

echo
echo "--- 3. Relay service unit file metadata ---"
UNIT="$(systemctl show ai-defense-relay.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    stat -c '%A %a %U:%G %s %n' "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- 4. Relay working-directory file inventory ---"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    RELAY_CWD="$(readlink -f "/proc/$PID/cwd")"
    if [ -d "$RELAY_CWD" ]; then
        find "$RELAY_CWD" -maxdepth 2 -type f \
          -printf '%M %u:%g %s %p\n' 2>/dev/null \
          | head -60
    fi
fi

echo
echo "--- 5. Relay-related systemd drop-in metadata ---"
systemctl show ai-defense-relay.service -p DropInPaths
systemctl show ai-defense-relay.service -p FragmentPath --value \
  | while IFS= read -r f; do
      [ -n "$f" ] && [ -d "${f}.d" ] && \
        find "${f}.d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %p\n'
    done

echo
echo "--- 6. Relay listener confirmation ---"
ss -lntp 2>/dev/null | awk 'NR==1 || /:8765[[:space:]]/'

echo
echo "--- 7. Wazuh custom integration and rules directory metadata ---"
for d in /var/ossec/integrations /var/ossec/etc/rules /var/ossec/etc/decoders; do
    if [ -d "$d" ]; then
        printf '\nDIRECTORY=%s\n' "$d"
        find "$d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %f\n' 2>/dev/null \
          | head -40
    else
        echo "NOT_FOUND=$d"
    fi
done

echo
echo "READ_ONLY_RELAY_DISCOVERY=YES"
echo "RELAY_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
