# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 1: Automatic Removal at Expiry
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c 'from pathlib import Path; import ast, shutil; p=Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py"); s=p.read_text(); old="if type(expires) is not int or expires <= 0:\n        raise FirewallError(\"nft_expiry_unverifiable\")"; new="if type(expires) is not int or expires < 0:\n        raise FirewallError(\"nft_expiry_unverifiable\")"; assert s.count(old)==1, "target_mismatch"; b=p.with_name(p.name+".pre-zero-expiry-20261218"); assert not b.exists(), "backup_exists"; shutil.copy2(p,b); updated=s.replace(old,new,1); ast.parse(updated); compile(updated,str(p),"exec"); p.write_text(updated); check=p.read_text(); ast.parse(check); compile(check,str(p),"exec"); assert new in check; print("BACKUP_CREATED:",b); print("SOURCE_UPDATED: true"); print("AST_PARSE: PASS"); print("COMPILE: PASS"); print("NFTABLES_INVOKED: false")'
