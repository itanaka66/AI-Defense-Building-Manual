# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.10 Registering the Agent
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 9 of chapter 14 in this part

/var/ossec/bin/agent-auth -m 192.168.0.220 -p 1515 -A lxc-prometheus
