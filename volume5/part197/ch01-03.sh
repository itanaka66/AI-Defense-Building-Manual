# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 1: Adding claim_lookup to the Executor
# Section: 1.2 Adding the Process
# Run on: LXC401
# Script 3 of chapter 1 in this part

set -eu
f=/usr/local/libexec/firewall-executor
python3 -c 'import ast,pathlib; p=pathlib.Path("/usr/local/libexec/firewall-executor"); s=p.read_text(); ast.parse(s); assert s.count("    elif action == \"claim_lookup\":\n")==1; assert s.count("    elif action == \"claim\":\n")==1; assert s.count("    elif action == \"inspect\":\n")==1; print("AST_AND_ACTION_COUNTS_OK")'
printf '%s\n' '--- diff check ---'
diff -u /usr/local/libexec/firewall-executor.pre-claim-lookup-20261216 "$f" || test "$?" -eq 1
printf '%s\n' '--- action locations ---'
grep -nE 'action == "(claim|claim_lookup|inspect)"|lookup_execution_claim' "$f"
printf '%s\n' '--- mode and hashes ---'
stat -c '%A %a %U:%G %n' "$f" /usr/local/libexec/firewall-executor.pre-claim-lookup-20261216
sha256sum "$f" /usr/local/libexec/firewall-executor.pre-claim-lookup-20261216
