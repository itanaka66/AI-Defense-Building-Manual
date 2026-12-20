# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 4: Checking with the Production Key Pair
# Run on: LXC401
# Script 1 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec python3 -c 'from firewall_inspect_signing import load_private_key, create_envelope, verify_envelope; print("signing_helper_import: OK")'
