# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.3 Applying
# Run on: security-core VM 220 (root)
# Script 12 of chapter 5 in this part

python3 -c 'import yaml, pathlib, os; src=pathlib.Path("/root/ai_defense_merged_internalusers.yml"); hp=pathlib.Path("/root/ai-defense-reader.new.hash"); dst=pathlib.Path("/root/ai_defense_merged_internalusers.updated.yml"); d=yaml.safe_load(src.read_text()); d["ai-defense-reader"]["hash"]=hp.read_text().strip(); dst.write_text(yaml.safe_dump(d,sort_keys=False,allow_unicode=True)); os.chmod(dst,0o600); print("UPDATED_CONFIG_CREATED; users=",len(d)-1,"; mode=600")'
