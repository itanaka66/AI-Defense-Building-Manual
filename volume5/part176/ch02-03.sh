# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 176 — Chapter 2: Trying It with a Test Table
# Section: 2.3 Automatic Removal at Expiry
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
import subprocess,time
name="lifecycle_expiry_probe_20261213"
def run(args):
    return subprocess.run(["nft",*args],text=True,capture_output=True)
created=False
try:
    r=run(["add","table","inet",name])
    if r.returncode: raise RuntimeError(r.stderr)
    created=True
    script=f"""table inet {name} {{
 set dynamic_block_v4 {{
  type ipv4_addr
  flags timeout
  timeout 15m
 }}
}}"""
    r=subprocess.run(["nft","-f","-"],input=script,text=True,capture_output=True)
    if r.returncode: raise RuntimeError(r.stderr)
    r=run(["add","element","inet",name,"dynamic_block_v4","{ 203.0.113.78 timeout 3s }"])
    if r.returncode: raise RuntimeError(r.stderr)
    time.sleep(4)
    r=run(["get","element","inet",name,"dynamic_block_v4","{ 203.0.113.78 }"])
    if r.returncode==0: raise RuntimeError("EXPIRED ELEMENT STILL PRESENT")
    print("TIMEOUT_AUTO_EXPIRY: PASS")
finally:
    if created:
        r=run(["delete","table","inet",name])
        print("TEMP_TABLE_CLEANUP:", "PASS" if r.returncode==0 else r.stderr.strip())
'
