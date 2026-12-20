# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 4: Broken nft Output
# Section: 4.2 Fixing
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -c '
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
s=p.read_text()
old="""            state = json.loads(result.stdout)
            sets = [item["set"] for item in state.get("nftables", []) if isinstance(item, dict) and isinstance(item.get("set"), dict) and item["set"].get("name") == "dynamic_block_v4" and item["set"].get("table") == "filter" and item["set"].get("family") == "inet"]
            if len(sets) == 0:
"""
new="""            state = json.loads(result.stdout)
            if not isinstance(state, dict) or not isinstance(state.get("nftables"), list):
                raise ValueError("invalid_nftables_structure")
            sets = [item["set"] for item in state["nftables"] if isinstance(item, dict) and isinstance(item.get("set"), dict) and item["set"].get("name") == "dynamic_block_v4" and item["set"].get("table") == "filter" and item["set"].get("family") == "inet"]
            if len(sets) == 0:
"""
assert s.count(old)==1, "inspect target mismatch"
old2="""            if len(sets) != 1 or sets[0].get("type") != "ipv4_addr" or "timeout" not in sets[0].get("flags", []):
                raise ValueError("unexpected_set_definition")
"""
new2="""            if len(sets) != 1 or sets[0].get("type") != "ipv4_addr" or not isinstance(sets[0].get("flags"), list) or "timeout" not in sets[0]["flags"]:
                raise ValueError("unexpected_set_definition")
"""
assert s.count(old2)==1, "flags target mismatch"
backup=p.with_name("firewall-executor.pre-nft-structure-20261215")
assert not backup.exists(), "backup already exists; stop"
backup.write_bytes(p.read_bytes())
s=s.replace(old,new).replace(old2,new2)
p.write_text(s)
print("inspect_structure_patch=APPLIED")
print("backup="+str(backup))
'
