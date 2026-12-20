# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 3: Running for Real in an Isolated Environment
# Section: 3.3 Blocking
# Run on: LXC401
# Script 5 of chapter 3 in this part

unshare -n sh -c '/usr/sbin/nft -f - <<EOF
add table inet filter
add chain inet filter input { type filter hook input priority 0; policy drop; }
add rule inet filter input ct state established,related accept
EOF
python3 -c '\''import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; f.run_nft(f.build_install_batch(f.inspect_installation_state())); r=f.block_ip("8.8.8.8",5); d=f.inspect_block_details("8.8.8.8"); print("BLOCK_RESULT:",r); print("BLOCK_DETAILS:",d); assert d and d.get("present") is True; print("ISOLATED_BLOCK_PASS")'\'''
