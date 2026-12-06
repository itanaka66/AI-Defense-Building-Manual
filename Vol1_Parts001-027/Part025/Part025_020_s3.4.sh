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
