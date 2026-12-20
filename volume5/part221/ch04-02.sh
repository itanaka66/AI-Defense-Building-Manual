# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 4: Loading the Private Key Safely
# Run on: LXC401
# Script 2 of chapter 4 in this part

id firewall-executor-test && sudo -u firewall-executor-test /usr/bin/python3 -c 'import cryptography; print("cryptography", cryptography.__version__)'
