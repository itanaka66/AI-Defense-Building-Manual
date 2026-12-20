# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 6: Removing the Transfer Account
# Section: 6.2 Deleting the User and Files
# Run on: VM 220
# Script 5 of chapter 6 in this part

rm -f /etc/ssh/authorized_keys/ai-defense-transfer && userdel ai-defense-transfer && groupdel ai-defense-transfer && rm -rf /srv/ai-defense-transfer && echo "TRANSFER_ACCOUNT_CLEANUP_DONE"
