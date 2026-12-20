# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.1 Backup and Copy
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec"); from firewall_inspect_signing import load_private_key; k=load_private_key("/etc/firewall-executor/inspect-ed25519.pem"); print("python:",sys.version.split()[0]); print("key_type:",type(k).__name__); print("signing_helper: OK")'
