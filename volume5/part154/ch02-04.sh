# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 2: Checking a Set with Timeout
# Section: 2.3 Container Capabilities
# Run on: LXC401
# Script 4 of chapter 2 in this part

grep -E '^(CapInh|CapPrm|CapEff|CapBnd|CapAmb):' /proc/self/status
