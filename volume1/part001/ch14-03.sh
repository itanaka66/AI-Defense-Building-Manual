# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.3 Checking Connectivity to the Manager
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 14 in this part

pct exec 103 -- bash -c '
for port in 1514 1515; do
  if timeout 3 bash -c "echo > /dev/tcp/192.168.0.220/$port" 2>/dev/null; then
    echo "TCP $port: CONNECT OK"
  else
    echo "TCP $port: CONNECT FAILED"
  fi
done
'
