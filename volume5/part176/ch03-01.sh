# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 176 — Chapter 3: Syntax-Checking a Draft of the Production Settings
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
from pathlib import Path
import subprocess,tempfile
src=Path("/etc/nftables.conf").read_text()
if src.count("flush ruleset")!=1 or src.count("table inet filter")!=1:
    raise SystemExit("ABORT: unexpected source structure")
if "dynamic_block_v4" in src:
    raise SystemExit("ABORT: dynamic set already present")
needle="table inet filter {"
rule="        ip saddr @dynamic_block_v4 drop\n"
anchor="        ct state established,related accept"
if src.count(anchor)!=1:
    raise SystemExit("ABORT: established rule anchor mismatch")
candidate=src.replace("flush ruleset\n","",1).replace(needle,"table inet lifecycle_candidate {\n    set dynamic_block_v4 {\n        type ipv4_addr\n        flags timeout\n        timeout 15m\n        gc-interval 1m\n    }",1).replace(anchor,rule+anchor,1)
candidate=candidate.replace("table inet filter {","table inet lifecycle_candidate {",1)
with tempfile.NamedTemporaryFile(mode="w",suffix=".nft",delete=False) as f:
    path=Path(f.name)
    f.write(candidate)
try:
    r=subprocess.run(["nft","-c","-f",str(path)],text=True,capture_output=True)
    print("NFT_CHECK_EXIT",r.returncode)
    print(r.stdout,end="")
    print(r.stderr,end="")
    if r.returncode: raise SystemExit("CANDIDATE_SYNTAX_CHECK: FAIL")
    print("CANDIDATE_SYNTAX_CHECK: PASS")
finally:
    path.unlink(missing_ok=True)
'
