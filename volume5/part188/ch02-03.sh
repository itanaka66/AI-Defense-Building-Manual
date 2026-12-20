# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 2: Reading the Set State as JSON
# Section: 2.2 Reading It from a Temporary Table
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
import subprocess
import json
import sys

table = "ai_defense_test"
commands = [
    ["add", "table", "inet", table],
    ["add", "set", "inet", table, "dynamic_block_v4",
     "{", "type", "ipv4_addr;", "flags", "timeout;", "timeout", "15m;", "}"],
    ["add", "element", "inet", table, "dynamic_block_v4",
     "{", "198.51.100.10", "timeout", "60s", "}"],
]
created = False
try:
    for command in commands:
        subprocess.run(["nft"] + command, check=True, capture_output=True, text=True)
        if command[1] == "table":
            created = True

    result = subprocess.run(
        ["nft", "-j", "list", "set", "inet", table, "dynamic_block_v4"],
        check=True, capture_output=True, text=True
    )
    data = json.loads(result.stdout)
    print(json.dumps(data, indent=2))
    print("temporary_set_json_query=PASS")
finally:
    if created:
        subprocess.run(
            ["nft", "delete", "table", "inet", table],
            check=False, capture_output=True, text=True
        )
        print("temporary_table_cleanup=ATTEMPTED")
'
