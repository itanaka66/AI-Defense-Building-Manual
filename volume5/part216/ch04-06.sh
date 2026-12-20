# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 6 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; calls=[]; f._read_nft_ruleset_snapshot=lambda: calls.append(1); exec("try:\n f.inspect_snapshot(\"192.168.0.1\")\n raise AssertionError(\"PRIVATE_IP_ACCEPTED\")\nexcept f.FirewallError as e:\n assert not calls,\"snapshot_called_before_validation\"\n print(\"PRIVATE_IP_REJECTED_BEFORE_NFT_PASS:\",e)\n print(\"SNAPSHOT_CALL_COUNT:\",len(calls))")'
