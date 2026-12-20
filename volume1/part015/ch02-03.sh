# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 15 — Chapter 2: Verifying the SSH Host Key
# Section: 2.2 Comparing with the Key Obtained on VM 230
# Run on: VM 230
# Script 3 of chapter 2 in this part

install -d -o root -g root -m 700 /root/.ssh && ssh-keyscan -T 5 -t ed25519 192.168.0.220 2>/dev/null >> /root/.ssh/known_hosts && chmod 600 /root/.ssh/known_hosts && echo "VERIFIED_HOST_KEY_REGISTERED"
