# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 3: Running for Real in an Isolated Environment
# Section: 3.2 Before and After Installation
# Run on: LXC401
# Script 4 of chapter 3 in this part

unshare -n sh -c '/usr/sbin/nft -f - <<EOF
add table inet filter
add chain inet filter input { type filter hook input priority 0; policy drop; }
add rule inet filter input ct state established,related accept
EOF
python3 -c '\''import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; s=f.inspect_installation_state(); assert s == {"installed":False,"set_present":False,"rule_present":False,"rule_handle":None}; b=f.build_install_batch(s); f.run_nft(b); t=f.inspect_installation_state(); print(t); assert t["installed"] is True and t["set_present"] is True and t["rule_present"] is True; print("ISOLATED_INSTALL_PASS")'\'''
