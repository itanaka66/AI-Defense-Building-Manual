# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 2: Creating a Read-Only Module
# Run on: LXC401
# Script 4 of chapter 2 in this part

PYTHONPATH=/usr/local/libexec python3 -c 'from firewall_inspect_snapshot import inspect_snapshot, validate_target, FirewallError; print("import: OK"); print("inspect_snapshot:", callable(inspect_snapshot)); print("validate_target:", callable(validate_target))'
