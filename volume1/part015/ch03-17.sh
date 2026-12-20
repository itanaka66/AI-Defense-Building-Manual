# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 3: The Transfer-Only Account
# Section: 3.6 Checking the SFTP Connection
# Run on: VM 230
# Script 17 of chapter 3 in this part

sftp -i /root/.ssh/ai-defense-transfer -o IdentitiesOnly=yes -o BatchMode=yes -b /dev/null ai-defense-transfer@192.168.0.220
