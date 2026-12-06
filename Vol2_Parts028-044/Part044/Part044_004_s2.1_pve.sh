echo "===== VERIFY CT310 IS STOPPED ====="
pct status 310

echo
echo "===== VERIFY NETWORK IS DISCONNECTED ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== START RESTORE TEST CONTAINER CT310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

echo
echo "===== VERIFY CT310 STATUS ====="
pct status 310

echo
echo "===== VERIFY CT109 REMAINS RUNNING ====="
pct status 109

echo
echo "===== VERIFY CT310 NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'
