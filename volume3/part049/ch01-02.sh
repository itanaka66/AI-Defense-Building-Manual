# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 1: Examining the Relay
# Section: 1.2 The Implementation File
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== VM220: AI DEFENSE RELAY IMPLEMENTATION LOCATION ====="

echo
echo "--- Service metadata (no command arguments or environment) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Running process executable and working directory ---"
RELAY_PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$RELAY_PID" ] && [ "$RELAY_PID" != "0" ]; then
  readlink -f "/proc/$RELAY_PID/exe"
  readlink -f "/proc/$RELAY_PID/cwd"
  echo
  echo "--- Python source files under service working directory ---"
  RELAY_CWD="$(readlink -f "/proc/$RELAY_PID/cwd")"
  find "$RELAY_CWD" -maxdepth 3 -type f -name '*.py' -printf '%p\n' 2>/dev/null | sort
else
  echo "RELAY_MAINPID_UNAVAILABLE"
fi

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
