# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 9: The Cause of a Flood of Events and the Fix
# Section: 9.4 Confirming the Cause
# Run on: LXC 105 lxc-grafana (root)
# Script 9 of chapter 9 in this part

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
