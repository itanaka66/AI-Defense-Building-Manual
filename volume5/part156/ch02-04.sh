# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 156 — Chapter 2: Building the Module
# Section: 2.3 Confirming That It Can Be Loaded
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec"); import firewall_authorization; print("MODULE_IMPORT_OK")'
