# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 2: Verifying the SSH Host Key
# Section: 2.1 Showing the Fingerprint on VM 220
# Run on: VM 220
# Script 1 of chapter 2 in this part

for f in /etc/ssh/ssh_host_*_key.pub; do [ -f "$f" ] && ssh-keygen -lf "$f"; done
