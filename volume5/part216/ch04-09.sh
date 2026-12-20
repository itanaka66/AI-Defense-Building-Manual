# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 9 of chapter 4 in this part

python3 -c 'import sys; from unittest.mock import patch; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; p=patch.object(f.subprocess,"run",side_effect=TimeoutError("synthetic timeout")); m=p.start(); exec("try:\n f._read_nft_ruleset_snapshot()\n raise AssertionError(\"EXECUTION_EXCEPTION_ACCEPTED\")\nexcept f.FirewallError as e:\n assert str(e)==\"nft_snapshot_execution_failed\",str(e)\n assert m.call_count==1\n print(\"SNAPSHOT_EXECUTION_EXCEPTION_FAIL_CLOSED_PASS:\",e)\n print(\"NFT_CALL_COUNT:\",m.call_count)"); p.stop()'
