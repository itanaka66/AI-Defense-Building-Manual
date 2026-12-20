# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 5: Restoring to LXC 110 and Testing
# Section: 5.3 Checking the Network Settings
# Run on: pve
# Script 5 of chapter 5 in this part

pct set 110 \
  --net0 name=eth0,bridge=vmbr0,hwaddr=BC:24:11:91:B7:76,link_down=1,ip=manual,ip6=manual \
  --onboot 0
