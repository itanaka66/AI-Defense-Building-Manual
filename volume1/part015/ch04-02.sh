# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 4: Carrying the CA Certificate and Token
# Section: 4.2 Receiving Them on VM 230
# Run on: VM 230
# Script 2 of chapter 4 in this part

sftp -i /root/.ssh/ai-defense-transfer -o IdentitiesOnly=yes -o BatchMode=yes ai-defense-transfer@192.168.0.220 <<'SFTP'
get /incoming/relay-ca.crt /root/relay-ca.crt
get /incoming/relay-api.token /root/relay-api.token
bye
SFTP
