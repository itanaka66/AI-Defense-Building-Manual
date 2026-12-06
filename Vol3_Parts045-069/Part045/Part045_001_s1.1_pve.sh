echo "===== PVE CONTAINERS (ID < 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo
echo "===== CONTAINER IDENTITIES AND NETWORK CONFIG ====="
for CT in $(pct list | awk 'NR > 1 && $1 < 400 {print $1}'); do
    echo
    echo "--- CT${CT} ---"
    pct config "$CT" | grep -E '^(hostname|net[0-9]+|unprivileged|onboot):'
done

echo
echo "===== VIRTUAL MACHINES ====="
qm list

echo
echo "===== OLLAMA VM101 STATUS ====="
qm status 101

echo
echo "===== CT109 STATUS ====="
pct status 109

echo
echo "===== CT310 STATUS ====="
pct status 310
