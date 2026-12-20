# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 3: Restarting
# Run on: VM 230
# Script 3 of chapter 3 in this part

python3 -c 'import urllib.request; paths=("/health","/ready"); [(lambda p: (lambda r: print(f"{p}: HTTP {r.status} | {r.read().decode()}"))(urllib.request.urlopen("http://127.0.0.1:8000"+p, timeout=5)))(p) for p in paths]'
