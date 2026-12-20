# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 4: Creating VM 220 (Security Core)
# Section: 4.2 Obtaining the Ubuntu Server 24.04.5 LTS ISO
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 4 in this part

openssl s_client \
  -connect releases.ubuntu.com:443 \
  -servername releases.ubuntu.com \
  </dev/null 2>/dev/null |
openssl x509 -noout -subject -ext subjectAltName
