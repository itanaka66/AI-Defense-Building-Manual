# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.4 The Scope of Document Read/Write Auditing (Compliance)
# Run on: security-core VM 220 (root)
# Script 11 of chapter 3 in this part

python3 - <<'PY'
import zipfile

jar = "/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar"
needle = b"COMPLIANCE_INTERNAL_CONFIG_WRITE"

with zipfile.ZipFile(jar) as z:
    matches = [
        name for name in z.namelist()
        if name.endswith(".class") and needle in z.read(name)
    ]

print("MATCH_COUNT:", len(matches))
for name in matches:
    print(name)
PY
