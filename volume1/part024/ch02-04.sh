# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.1 The Plugin Files
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

python3 - <<'PY'
from zipfile import ZipFile

path = "/usr/share/wazuh-indexer/plugins/opensearch-security/opensearch-security-2.19.6.0.jar"
with ZipFile(path) as jar:
    print(jar.read("static_config/static_audit.yml").decode("utf-8"))
PY
