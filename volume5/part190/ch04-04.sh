# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 4: Broken nft Output
# Section: 4.2 Fixing
# Run on: LXC401
# Script 4 of chapter 4 in this part

python3 -c '
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
s=p.read_text()
old="""            if not isinstance(state, dict) or not isinstance(state.get("nftables"), list):
                raise ValueError("invalid_nftables_structure")
            sets = [item["set"] for item in state["nftables"] if isinstance(item, dict) and isinstance(item.get("set"), dict) and item["set"].get("name") == "dynamic_block_v4" and item["set"].get("table") == "filter" and item["set"].get("family") == "inet"]
"""
new="""            if not isinstance(state, dict) or not isinstance(state.get("nftables"), list) or any(not isinstance(item, dict) for item in state["nftables"]):
                raise ValueError("invalid_nftables_structure")
            sets = [item["set"] for item in state["nftables"] if isinstance(item.get("set"), dict) and item["set"].get("name") == "dynamic_block_v4" and item["set"].get("table") == "filter" and item["set"].get("family") == "inet"]
"""
assert s.count(old)==1, "inspect structure target mismatch"
p.write_text(s.replace(old,new))
print("nftables_entry_validation=APPLIED")
'
