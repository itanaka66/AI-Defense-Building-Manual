echo "===== DISABLE TEST CONTAINER NETWORK ====="
pct set 310 --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual

echo
echo "===== VERIFY NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== VERIFY CONTAINER IS STOPPED ====="
pct status 310
