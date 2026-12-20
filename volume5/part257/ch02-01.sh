# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 257 — Chapter 2: Confirming the Keys Match
# Run on: LXC401
# Script 1 of chapter 2 in this part

printf '%s\n' '--- PUBLIC KEY FORMAT ---' && head -2 /etc/firewall-executor/inspect-ed25519.pub && printf '%s\n' '--- PUBLIC KEY DER SHA256 ---' && openssl pkey -pubin -in /etc/firewall-executor/inspect-ed25519.pub -outform DER 2>/dev/null | sha256sum && printf '%s\n' '--- PRIVATE/PUBLIC KEY MATCH ---' && openssl pkey -in /etc/firewall-executor/inspect-ed25519.pem -pubout -outform DER 2>/dev/null | sha256sum && printf '%s\n' '--- PRODUCTION MODULE IMPORT CHECK ---' && PYTHONPATH=/usr/local/libexec /usr/bin/python3 -c 'import firewall_authorization,firewall_authorization_db,firewall_inspect_signing,firewall_inspect_snapshot; print("PRODUCTION_IMPORT_PASS"); print("snapshot_api:",callable(firewall_inspect_snapshot.inspect_snapshot),issubclass(firewall_inspect_snapshot.FirewallError,Exception))'
