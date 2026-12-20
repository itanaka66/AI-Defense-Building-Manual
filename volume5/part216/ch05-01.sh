# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 5: Reading the Real nftables
# Run on: LXC401
# Script 1 of chapter 5 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; r=f.inspect_snapshot("8.8.8.8"); print("LIVE_SNAPSHOT_READ_PASS"); print(r)'
