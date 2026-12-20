# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 10 — Chapter 3: OS Updates and Initial Checks
# Section: 3.2 SSH State
# Run on: VM 230 ai-defense-manager (root)
# Script 10 of chapter 3 in this part

if [ -s /home/aidefense/.ssh/authorized_keys ]; then echo "AUTHORIZED_KEYS_PRESENT"; wc -l < /home/aidefense/.ssh/authorized_keys; else echo "NO_USER_AUTHORIZED_KEYS"; fi
