# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 11: Installing the Wazuh Agent on the Proxmox Host
# Section: 11.4 Checking Connectivity to the Agent Ports
# Run on: the Proxmox host (root@pve)
# Script 8 of chapter 11 in this part

for port in 1514 1515; do
  if timeout 3 bash -c "echo > /dev/tcp/192.168.0.220/$port" 2>/dev/null; then
    echo "TCP $port: CONNECT OK"
  else
    echo "TCP $port: CONNECT FAILED"
  fi
done
