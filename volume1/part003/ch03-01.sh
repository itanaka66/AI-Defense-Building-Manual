# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.1 Checking the TLS Handshake
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 3 in this part

qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL TLS HANDSHAKE ====="

timeout 10 openssl s_client \
  -starttls postgres \
  -connect 192.168.0.151:5432 \
  -servername postgresql.neomedia.mydns.jp \
  -showcerts </dev/null 2>&1 \
  | grep -E "CONNECTED|subject=|issuer=|Protocol|Cipher|Verify return code|BEGIN CERTIFICATE|END CERTIFICATE"
'
