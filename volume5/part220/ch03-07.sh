# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 3: Running for Real in an Isolated Environment
# Section: 3.5 Expiry
# Run on: LXC401
# Script 7 of chapter 3 in this part

unshare -n sh -c '/usr/sbin/nft -f - <<EOF
add table inet filter
add chain inet filter input { type filter hook input priority 0; policy drop; }
add rule inet filter input ct state established,related accept
EOF
python3 -c '\''import sys,time; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; f.run_nft(f.build_install_batch(f.inspect_installation_state())); r=f.block_ip("8.8.8.8",2); print("INITIAL:",r); time.sleep(4); d=f.inspect_block_details("8.8.8.8"); print("AFTER_EXPIRY:",d); assert not d or d.get("present") is False; print("ISOLATED_TTL_EXPIRY_PASS")'\'''
