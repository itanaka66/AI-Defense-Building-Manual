# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 4: Carrying the CA Certificate and Token
# Section: 4.2 Receiving Them on VM 230
# Run on: VM 230
# Script 3 of chapter 4 in this part

install -o root -g ai-defense -m 640 /root/relay-ca.crt /etc/ai-defense-manager/credentials/relay-ca.crt && install -o root -g ai-defense -m 640 /root/relay-api.token /etc/ai-defense-manager/credentials/relay-api.token && rm -f /root/relay-ca.crt /root/relay-api.token && stat -c '%A %U:%G %s bytes %n' /etc/ai-defense-manager/credentials/relay-ca.crt /etc/ai-defense-manager/credentials/relay-api.token
