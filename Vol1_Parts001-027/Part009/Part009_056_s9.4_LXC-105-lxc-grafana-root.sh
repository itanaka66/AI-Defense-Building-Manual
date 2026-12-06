echo "=== IPMI SYSFS ==="
ls -la /sys/class/ipmi/

echo
echo "=== IPMI DEVICE NODES ==="
for p in /dev/ipmi0 /dev/ipmi/0 /dev/ipmidev/0; do
  if [ -e "$p" ]; then
    ls -l "$p"
  else
    echo "$p : absent"
  fi
done

echo
echo "=== IPMI DEVICE REFERENCES ==="
find /sys/class/ipmi -maxdepth 2 -type l -printf '%p -> %l\n' 2>/dev/null
