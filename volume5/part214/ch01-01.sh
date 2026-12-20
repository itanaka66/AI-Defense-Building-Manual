# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 214 — Chapter 1: Checking the Shape of the Element JSON
# Run on: LXC401
# Script 1 of chapter 1 in this part

unshare --net python3 -c 'import subprocess; b="add table inet filter\nadd set inet filter dynamic_block_v4 { type ipv4_addr; flags timeout; timeout 900s; }\nadd element inet filter dynamic_block_v4 { 9.9.9.9 timeout 60s }\n"; p=subprocess.run(["/usr/sbin/nft","-f","-"],input=b,text=True,capture_output=True,timeout=5); print("SETUP_RC:",p.returncode); print("SETUP_STDERR:",p.stderr.strip()); q=subprocess.run(["/usr/sbin/nft","-j","list","set","inet","filter","dynamic_block_v4"],text=True,capture_output=True,timeout=5); print("INSPECT_RC:",q.returncode); print(q.stdout); print("INSPECT_STDERR:",q.stderr.strip()); raise SystemExit(q.returncode)'
