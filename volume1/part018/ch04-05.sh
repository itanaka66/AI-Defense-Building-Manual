# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 4: Allowing Writes in systemd
# Section: 4.2 Permissions of the Storage Location
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 4 in this part

runuser -u ai-defense -- test -w /opt/ai-defense-manager/data && echo "SQLITE_DATA_WRITABLE: OK" || echo "SQLITE_DATA_WRITABLE: NG"
