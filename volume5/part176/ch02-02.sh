# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 176 — Chapter 2: Trying It with a Test Table
# Section: 2.2 Adding and Looking Up
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 -c '
import subprocess
name="lifecycle_probe_20261213"
def run(args):
    return subprocess.run(["nft",*args],text=True,capture_output=True)
try:
    r=run(["add","table","inet",name])
    if r.returncode: raise RuntimeError(r.stderr)
    script=f"""table inet {name} {{
 set dynamic_block_v4 {{
  type ipv4_addr
  flags timeout
  timeout 15m
 }}
}}"""
    r=subprocess.run(["nft","-f","-"],input=script,text=True,capture_output=True)
    if r.returncode: raise RuntimeError(r.stderr)
    r=run(["add","element","inet",name,"dynamic_block_v4","{ 203.0.113.77 timeout 5s }"])
    if r.returncode: raise RuntimeError(r.stderr)
    r=run(["get","element","inet",name,"dynamic_block_v4","{ 203.0.113.77 }"])
    if r.returncode: raise RuntimeError(r.stderr)
    print("ELEMENT_REGISTER_AND_LOOKUP: PASS")
    print(r.stdout.strip())
finally:
    r=run(["delete","table","inet",name])
    print("TEMP_TABLE_CLEANUP:", "PASS" if r.returncode==0 else r.stderr.strip())
'
